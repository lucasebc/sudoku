import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_labels.dart';
import '../models/difficulty.dart';
import '../models/game_history.dart';
import '../models/game_score.dart';
import '../models/sudoku_board.dart';
import '../sudoku/hint_engine.dart';
import '../utils/game_history_store.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import 'game_summary_screen.dart';

/// The main game screen that wires together the board, grid and number pad.
class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final SudokuBoard? initialBoard;

  const GameScreen({
    super.key,
    this.difficulty = Difficulty.medium,
    this.initialBoard,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late Difficulty _difficulty;
  late SudokuBoard _board;
  final Set<(int, int)> _selectedCells = {};
  (int, int)? _highlightAnchor;
  bool _draftMode = false;
  bool _generating = false;
  bool _leavePromptOpen = false;

  Duration _elapsed = Duration.zero;
  DateTime? _segmentStartedAt;
  Timer? _ticker;
  bool _timerRunning = false;
  bool _manuallyPaused = false;

  int _mistakes = 0;
  bool _continuePromptShown = false;

  /// Cell that should play a brief correct/wrong fill animation.
  (int, int)? _feedbackCell;
  bool _feedbackCorrect = false;
  int _feedbackToken = 0;

  final GameScore _gameScore = GameScore();
  final List<GameMoveRecord> _matchMoves = [];
  int _hintsUsed = 0;
  (int, int)? _hintAnchor;
  HintPlacement? _pendingHint;

  /// Digit to emphasize in notes when a filled cell is selected.
  int? get _highlightedDigit {
    final anchor = _highlightAnchor;
    if (anchor == null) return null;
    final value = _board.cells[anchor.$1][anchor.$2].value;
    return value == 0 ? null : value;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _difficulty = widget.difficulty;
    _board =
        widget.initialBoard ?? SudokuBoard.generateWithClues(_difficulty.clues);
    _startTimer();
  }

  @override
  void dispose() {
    _pauseTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (mounted &&
            !_manuallyPaused &&
            ModalRoute.of(context)?.isCurrent == true) {
          _startTimer();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _pauseTimer();
        if (mounted) setState(() {});
    }
  }

  void _startTimer() {
    if (_manuallyPaused || _timerRunning) return;
    _timerRunning = true;
    _segmentStartedAt = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_timerRunning) return;
      setState(() {});
    });
  }

  void _pauseTimer() {
    if (!_timerRunning) return;
    if (_segmentStartedAt != null) {
      _elapsed += DateTime.now().difference(_segmentStartedAt!);
      _segmentStartedAt = null;
    }
    _timerRunning = false;
    _ticker?.cancel();
    _ticker = null;
  }

  void _toggleManualPause() {
    setState(() {
      if (_manuallyPaused) {
        _manuallyPaused = false;
        _startTimer();
      } else {
        _manuallyPaused = true;
        _pauseTimer();
      }
    });
  }

  void _resetTimer() {
    _pauseTimer();
    _elapsed = Duration.zero;
    _manuallyPaused = false;
    _startTimer();
  }

  Duration get _displayedElapsed {
    var total = _elapsed;
    if (_timerRunning && _segmentStartedAt != null) {
      total += DateTime.now().difference(_segmentStartedAt!);
    }
    return total;
  }

  String _formatElapsed(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  void _onCellTap((int, int) position) {
    setState(() {
      if (_draftMode) {
        // Each tap starts a fresh selection (multi-select is via drag).
        // Filled cells are selectable for highlight, but notes won't change them.
        if (_selectedCells.length == 1 && _selectedCells.contains(position)) {
          _clearSelection();
        } else {
          _selectedCells
            ..clear()
            ..add(position);
          _highlightAnchor = position;
        }
      } else {
        if (_selectedCells.length == 1 && _selectedCells.contains(position)) {
          _clearSelection();
        } else {
          _selectedCells
            ..clear()
            ..add(position);
          _highlightAnchor = position;
        }
      }
    });
  }

  void _onSelectionDragStart() {
    if (!_draftMode) return;
    setState(_clearSelection);
  }

  void _onCellDragged((int, int) position) {
    if (!_draftMode) return;
    setState(() {
      _selectedCells.add(position);
      _highlightAnchor = position;
    });
  }

  void _clearSelection() {
    _selectedCells.clear();
    _highlightAnchor = null;
  }

  void _recordScoringMove({
    int? row,
    int? col,
    int? value,
    required ScoreAward award,
    required MoveSource source,
    String? hintTitle,
    String? hintText,
  }) {
    final previousScore =
        _matchMoves.isEmpty ? 0 : _matchMoves.last.runningScore;
    var runningScore = previousScore;

    runningScore += award.basePoints;
    _matchMoves.add(
      GameMoveRecord(
        row: row,
        col: col,
        value: value,
        pointsGained: award.basePoints,
        runningScore: runningScore,
        combo: award.combo,
        source: source,
        hintTitle: hintTitle,
        hintText: hintText,
      ),
    );

    void appendCompletionBonus({
      required int bonusPoints,
      required MoveSource bonusSource,
    }) {
      if (bonusPoints <= 0) return;
      runningScore += bonusPoints;
      _matchMoves.add(
        GameMoveRecord(
          pointsGained: bonusPoints,
          runningScore: runningScore,
          combo: award.combo,
          source: bonusSource,
        ),
      );
    }

    appendCompletionBonus(
      bonusPoints: award.rowBonusPoints,
      bonusSource: MoveSource.bonusRowCompletion,
    );
    appendCompletionBonus(
      bonusPoints: award.colBonusPoints,
      bonusSource: MoveSource.bonusColCompletion,
    );
    appendCompletionBonus(
      bonusPoints: award.boxBonusPoints,
      bonusSource: MoveSource.bonusBoxCompletion,
    );
  }

  Future<void> _onNumberTap(int number) async {
    if (_manuallyPaused) return;

    if (_draftMode) {
      if (_selectedCells.isEmpty) return;
      setState(() {
        _gameScore.markNotesUsed();
        _board.toggleNoteOnCells(_selectedCells, number);
      });
      return;
    }

    if (_selectedCells.length != 1) return;
    final (row, col) = _selectedCells.first;
    if (!_board.isEditable(row, col)) return;

    final wrong = number != _board.solution[row][col];
    setState(() {
      _board.setCell(row, col, number);
      if (wrong) {
        _mistakes++;
        _gameScore.registerMistake();
        _matchMoves.add(
          GameMoveRecord(
            row: row,
            col: col,
            value: number,
            pointsGained: 0,
            runningScore: _gameScore.score,
            combo: _gameScore.combo,
            source: MoveSource.wrong,
          ),
        );
      } else {
        final award = _gameScore.registerCorrect(
          row: row,
          col: col,
          board: _board,
          difficulty: _difficulty,
        );
        if (award != null) {
          _recordScoringMove(
            row: row,
            col: col,
            value: number,
            award: award,
            source: MoveSource.manual,
          );
        }
      }
      _feedbackCell = (row, col);
      _feedbackCorrect = !wrong;
      _feedbackToken++;
    });

    if (_board.isSolved) {
      _pauseTimer();
      await _finishGame();
      return;
    }

    if (wrong &&
        _mistakes == _difficulty.continuePromptAt &&
        !_continuePromptShown) {
      await _showContinueAfterMistakesDialog();
    }
  }

  Future<void> _showContinueAfterMistakesDialog() async {
    _continuePromptShown = true;
    _pauseTimer();
    final l10n = AppLocalizations.of(context);
    final continuePlaying = await _confirmAction(
      title: l10n.gameTooManyMistakesTitle,
      message: l10n.gameTooManyMistakesMessage(
        _mistakes,
        difficultyLabel(l10n, _difficulty),
      ),
      confirmLabel: l10n.gameContinue,
    );
    if (!mounted) return;
    if (!continuePlaying) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (!_manuallyPaused) _startTimer();
  }

  void _onUndo() {
    if (_manuallyPaused) return;
    setState(() {
      _board.undo();
    });
  }

  Future<void> _confirmReset() async {
    _pauseTimer();
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmAction(
      title: l10n.gameResetTitle,
      message: l10n.gameResetMessage,
      confirmLabel: l10n.gameReset,
    );
    if (!mounted) return;
    if (!confirmed) {
      if (!_manuallyPaused) _startTimer();
      return;
    }
    setState(() {
      _board.reset();
      _clearSelection();
      _mistakes = 0;
      _continuePromptShown = false;
      _hintsUsed = 0;
      _hintAnchor = null;
      _pendingHint = null;
      _gameScore.reset();
      _matchMoves.clear();
    });
    _resetTimer();
  }

  Future<void> _onHint() async {
    if (_manuallyPaused) return;
    if (_pendingHint != null) return;
    if (_difficulty.hintLimit <= 0) return;
    if (_hintsUsed >= _difficulty.hintLimit) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.gameNoHintsLeft(_hintsUsed, _difficulty.hintLimit),
          ),
        ),
      );
      return;
    }

    final hint = _board.findHint();
    if (hint == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).gameNoHintAvailable)),
      );
      return;
    }

    setState(() {
      _pendingHint = hint;
      _hintAnchor = (hint.row, hint.col);
      _selectedCells
        ..clear()
        ..add((hint.row, hint.col));
      _highlightAnchor = (hint.row, hint.col);
    });
  }

  Future<void> _confirmHint() async {
    final hint = _pendingHint;
    if (hint == null || _manuallyPaused) return;
    final l10n = AppLocalizations.of(context);
    if (!_board.isEditable(hint.row, hint.col)) {
      setState(() {
        _pendingHint = null;
        _hintAnchor = null;
      });
      return;
    }

    var solved = false;
    setState(() {
      _board.setCell(hint.row, hint.col, hint.value);
      final award = _gameScore.registerCorrect(
        row: hint.row,
        col: hint.col,
        board: _board,
        difficulty: _difficulty,
        fromHint: true,
      );
      if (award != null) {
        _recordScoringMove(
          row: hint.row,
          col: hint.col,
          value: hint.value,
          award: award,
          source: MoveSource.hint,
          hintTitle: techniqueLabel(l10n, hint.technique),
          hintText: hintDescription(l10n, hint),
        );
      }
      _hintsUsed++;
      _feedbackCell = (hint.row, hint.col);
      _feedbackCorrect = true;
      _feedbackToken++;
      _pendingHint = null;
      _hintAnchor = null;
      solved = _board.isSolved;
    });

    if (solved) {
      _pauseTimer();
      await _finishGame();
    }
  }

  void _dismissHint() {
    if (_pendingHint == null) return;
    setState(() {
      _pendingHint = null;
      _hintAnchor = null;
    });
  }

  Future<void> _newGame({Difficulty? difficulty}) async {
    if (_generating) return;
    setState(() => _generating = true);
    _pauseTimer();
    final l10n = AppLocalizations.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.gameGenerating),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      final nextDifficulty = difficulty ?? _difficulty;
      final board = await SudokuBoard.generateAsync(difficulty: nextDifficulty);
      if (!mounted) return;
      Navigator.of(context).pop();
      setState(() {
        _difficulty = nextDifficulty;
        _board = board;
        _clearSelection();
        _draftMode = false;
        _mistakes = 0;
        _continuePromptShown = false;
        _hintsUsed = 0;
        _hintAnchor = null;
        _pendingHint = null;
        _gameScore.reset();
        _matchMoves.clear();
      });
      _resetTimer();
    } catch (error, stack) {
      debugPrint('Puzzle generation failed: $error\n$stack');
      if (!mounted) return;
      Navigator.of(context).pop();
      if (!_manuallyPaused) _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.gameGenerateFailed)),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _goToMenu() async {
    if (_leavePromptOpen) return;
    _leavePromptOpen = true;
    _pauseTimer();
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmAction(
      title: l10n.gameLeaveTitle,
      message: l10n.gameLeaveMessage,
      confirmLabel: l10n.gameLeave,
    );
    _leavePromptOpen = false;
    if (!mounted) return;
    if (!confirmed) {
      if (!_manuallyPaused) _startTimer();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _onSystemPop() async {
    await _goToMenu();
  }

  Future<bool> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.gameCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _showWinDialog() async {
    final l10n = AppLocalizations.of(context);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'win-popup',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) =>
          _AutoDismissWinPopup(
        title: l10n.gameWinTitle,
        message: l10n.gameWinMessage,
        autoDismissAfter: const Duration(seconds: 1),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _finishGame() async {
    final scoreBeforeBonuses = _gameScore.score;
    _gameScore.applyCompletionBonuses(
      difficulty: _difficulty,
      elapsed: _displayedElapsed,
    );
    if (mounted) setState(() {});

    final result = _gameScore.toResult(
      difficulty: _difficulty,
      elapsed: _displayedElapsed,
    );

    var runningScore = scoreBeforeBonuses;
    void appendBonusEvent(MoveSource source, int bonusPoints) {
      if (bonusPoints <= 0) return;
      runningScore += bonusPoints;
      _matchMoves.add(
        GameMoveRecord(
          pointsGained: bonusPoints,
          runningScore: runningScore,
          combo: _gameScore.combo,
          source: source,
        ),
      );
    }

    appendBonusEvent(MoveSource.bonusCompletion, result.completionBonus);
    appendBonusEvent(MoveSource.bonusNoNotes, result.noNotesBonus);
    appendBonusEvent(MoveSource.bonusEfficiency, result.efficiencyBonus);
    appendBonusEvent(MoveSource.bonusTime, result.timeBonus);

    final historyEntry = GameHistoryEntry(
      playedAt: DateTime.now(),
      result: result,
      moves: List<GameMoveRecord>.from(_matchMoves),
    );
    await GameHistoryStore.appendHistory(historyEntry);

    if (!mounted) return;
    await _showWinDialog();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GameSummaryScreen(
            result: result,
            focusedHistoryPlayedAtMs:
                historyEntry.playedAt.millisecondsSinceEpoch,
            onNextGame: () {
              Navigator.of(context).pop();
              _newGame();
            },
            onBackToMenu: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorsLabel = _difficulty.allowedMistakes == 0
        ? '$_mistakes'
        : '$_mistakes/${_difficulty.allowedMistakes}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onSystemPop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const statusBlockHeight = 28.0;
                      const gap = 6.0;
                      final side = math.min(
                        constraints.maxWidth,
                        constraints.maxHeight - statusBlockHeight - gap,
                      );

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: _GameStatusBar(
                              difficulty: difficultyLabel(l10n, _difficulty),
                              time: _formatElapsed(_displayedElapsed),
                              score: _gameScore.score,
                              errors: _mistakes,
                              errorsLabel: errorsLabel,
                            ),
                          ),
                          const SizedBox(height: gap),
                          SizedBox(
                            width: side,
                            height: side,
                            child: Stack(
                              children: [
                                SudokuGrid(
                                  board: _board,
                                  selectedCells: _selectedCells,
                                  highlightAnchor: _pendingHint == null
                                      ? _highlightAnchor
                                      : null,
                                  hintAnchor: _hintAnchor,
                                  highlightedDigit: _highlightedDigit,
                                  draftMode: _draftMode,
                                  feedbackCell: _feedbackCell,
                                  feedbackCorrect: _feedbackCorrect,
                                  feedbackToken: _feedbackToken,
                                  onCellTap: _onCellTap,
                                  onSelectionDragStart: _onSelectionDragStart,
                                  onCellDragged: _onCellDragged,
                                ),
                                if (_manuallyPaused)
                                  const Positioned.fill(
                                    child: _PauseOverlay(),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      _GameActions(
                        onMenu: _goToMenu,
                        onReset: _confirmReset,
                        onHint: _onHint,
                        hintEnabled: _pendingHint == null &&
                            _difficulty.hintLimit > 0 &&
                            _hintsUsed < _difficulty.hintLimit &&
                            !_manuallyPaused,
                        hintLabel: _difficulty.hintLimit <= 0
                            ? l10n.gameHint
                            : l10n.gameHintWithCount(
                                _difficulty.hintLimit - _hintsUsed,
                              ),
                      ),
                      const SizedBox(height: 10),
                      if (_pendingHint != null)
                        _HintCoachPanel(
                          hint: _pendingHint!,
                          hintsRemaining: _difficulty.hintLimit - _hintsUsed,
                          hintLimit: _difficulty.hintLimit,
                          onGotIt: _confirmHint,
                          onDismiss: _dismissHint,
                        )
                      else
                        NumberPad(
                          onNumberTap: _onNumberTap,
                          onUndo: _onUndo,
                          onPauseToggle: _toggleManualPause,
                          onDraftToggle: () {
                            setState(() {
                              _draftMode = !_draftMode;
                              if (!_draftMode) {
                                // Keep at most one cell when leaving draft mode.
                                if (_selectedCells.length > 1) {
                                  final keep =
                                      _highlightAnchor ?? _selectedCells.first;
                                  _selectedCells
                                    ..clear()
                                    ..add(keep);
                                  _highlightAnchor = keep;
                                }
                              }
                            });
                          },
                          draftMode: _draftMode,
                          paused: _manuallyPaused,
                          canUndo: _board.canUndo,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AutoDismissWinPopup extends StatefulWidget {
  final String title;
  final String message;
  final Duration autoDismissAfter;

  const _AutoDismissWinPopup({
    required this.title,
    required this.message,
    required this.autoDismissAfter,
  });

  @override
  State<_AutoDismissWinPopup> createState() => _AutoDismissWinPopupState();
}

class _AutoDismissWinPopupState extends State<_AutoDismissWinPopup> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.autoDismissAfter, () {
      if (!mounted) return;
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.96, end: 1),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutBack,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 28,
                    spreadRadius: 2,
                    offset: Offset(0, 10),
                    color: Color(0x33000000),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      color: colors.primary,
                      size: 44,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        height: 1.3,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HintCoachPanel extends StatelessWidget {
  final HintPlacement hint;
  final int hintsRemaining;
  final int hintLimit;
  final VoidCallback onGotIt;
  final VoidCallback onDismiss;

  const _HintCoachPanel({
    required this.hint,
    required this.hintsRemaining,
    required this.hintLimit,
    required this.onGotIt,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: colors.surfaceContainerHighest,
      elevation: 1,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb, color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.gameHintTechniqueValue(
                        techniqueLabel(l10n, hint.technique),
                        hint.value,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.gameHintDismiss,
                    visualDensity: VisualDensity.compact,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    hintDescription(l10n, hint),
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      height: 1.35,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.gameHintLeftAfter(hintsRemaining - 1, hintLimit),
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: onGotIt,
                    child: Text(l10n.gameGotIt),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: colors.surface.withOpacity(0.94),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pause_circle_outline,
              size: 48,
              color: colors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.gamePaused,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.gameTapPlay,
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameStatusBar extends StatelessWidget {
  final String difficulty;
  final String time;
  final int score;
  final int errors;
  final String errorsLabel;

  const _GameStatusBar({
    required this.difficulty,
    required this.time,
    required this.score,
    required this.errors,
    required this.errorsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatusItem(label: l10n.gameDiff, value: difficulty),
        ),
        Expanded(
          child: _StatusItem(label: l10n.gameTime, value: time),
        ),
        Expanded(
          child: _StatusItem(
            label: l10n.gameScore,
            value: '$score',
            animateKey: score,
            pulseKind: _StatusPulse.positive,
          ),
        ),
        Expanded(
          child: _StatusItem(
            label: l10n.gameErrors,
            value: errorsLabel,
            animateKey: errors,
            pulseKind: _StatusPulse.negative,
          ),
        ),
      ],
    );
  }
}

enum _StatusPulse { none, positive, negative }

class _StatusItem extends StatefulWidget {
  final String label;
  final String value;
  final Object? animateKey;
  final _StatusPulse pulseKind;

  const _StatusItem({
    required this.label,
    required this.value,
    this.animateKey,
    this.pulseKind = _StatusPulse.none,
  });

  @override
  State<_StatusItem> createState() => _StatusItemState();
}

class _StatusItemState extends State<_StatusItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  Object? _lastKey;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _lastKey = widget.animateKey;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.18), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1), weight: 65),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    // Skip the initial mount pulse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ready = true;
    });
  }

  @override
  void didUpdateWidget(covariant _StatusItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && widget.animateKey != null && widget.animateKey != _lastKey) {
      _lastKey = widget.animateKey;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pulseColor = switch (widget.pulseKind) {
      _StatusPulse.positive => const Color(0xFF2E7D32),
      _StatusPulse.negative => colors.error,
      _StatusPulse.none => colors.primary,
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: colors.onSurfaceVariant,
          ),
        ),
        Flexible(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.isAnimating ? (1 - _controller.value) : 0.0;
              final bg = Color.alphaBlend(
                pulseColor.withOpacity(0.18 * t),
                colors.primary.withOpacity(0.12),
              );
              final fg = Color.lerp(colors.primary, pulseColor, t * 0.85)!;
              return Transform.scale(
                scale: widget.pulseKind == _StatusPulse.none ? 1 : _scale.value,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _GameActions extends StatelessWidget {
  final VoidCallback onMenu;
  final VoidCallback onReset;
  final VoidCallback onHint;
  final bool hintEnabled;
  final String hintLabel;

  const _GameActions({
    required this.onMenu,
    required this.onReset,
    required this.onHint,
    this.hintEnabled = true,
    required this.hintLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _ActionChip(
            icon: Icons.home_outlined,
            label: l10n.gameMenu,
            onTap: onMenu,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ActionChip(
            icon: Icons.refresh,
            label: l10n.gameReset,
            onTap: onReset,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ActionChip(
            icon: Icons.lightbulb_outline,
            label: hintLabel,
            onTap: onHint,
            enabled: hintEnabled,
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = enabled ? colors.primary : colors.surfaceContainerHighest;
    final fg = enabled ? colors.onPrimary : colors.onSurface.withOpacity(0.35);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

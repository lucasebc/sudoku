import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sudoku'**
  String get appTitle;

  /// No description provided for @menuTagline.
  ///
  /// In en, this message translates to:
  /// **'Challenge your logic. Complete the grid.'**
  String get menuTagline;

  /// No description provided for @menuPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get menuPlay;

  /// No description provided for @menuHowToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get menuHowToPlay;

  /// No description provided for @menuHistory.
  ///
  /// In en, this message translates to:
  /// **'Games & history'**
  String get menuHistory;

  /// No description provided for @menuThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get menuThemeLight;

  /// No description provided for @menuThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get menuThemeDark;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuLangEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get menuLangEn;

  /// No description provided for @menuLangPt.
  ///
  /// In en, this message translates to:
  /// **'PT'**
  String get menuLangPt;

  /// No description provided for @menuChooseDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Choose difficulty'**
  String get menuChooseDifficulty;

  /// No description provided for @menuPuzzleGeneratingHint.
  ///
  /// In en, this message translates to:
  /// **'The puzzle will be generated next.'**
  String get menuPuzzleGeneratingHint;

  /// No description provided for @menuGeneratingPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Generating puzzle…'**
  String get menuGeneratingPuzzle;

  /// No description provided for @menuGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate puzzle. Try again.'**
  String get menuGenerateFailed;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get difficultyExpert;

  /// No description provided for @difficultyExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get difficultyExtreme;

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToTitle;

  /// No description provided for @howToWhatIsTitle.
  ///
  /// In en, this message translates to:
  /// **'What is Sudoku?'**
  String get howToWhatIsTitle;

  /// No description provided for @howToWhatIsBody.
  ///
  /// In en, this message translates to:
  /// **'Sudoku is a logic puzzle on a 9×9 grid divided into nine 3×3 boxes.'**
  String get howToWhatIsBody;

  /// No description provided for @howToObjective.
  ///
  /// In en, this message translates to:
  /// **'Goal:'**
  String get howToObjective;

  /// No description provided for @howToBulletFill.
  ///
  /// In en, this message translates to:
  /// **'Fill every cell with the numbers 1 through 9.'**
  String get howToBulletFill;

  /// No description provided for @howToBulletRow.
  ///
  /// In en, this message translates to:
  /// **'Each row must contain every number from 1 to 9 with no repeats.'**
  String get howToBulletRow;

  /// No description provided for @howToBulletCol.
  ///
  /// In en, this message translates to:
  /// **'Each column must contain every number from 1 to 9 with no repeats.'**
  String get howToBulletCol;

  /// No description provided for @howToBulletBox.
  ///
  /// In en, this message translates to:
  /// **'Each 3×3 box must contain every number from 1 to 9 with no repeats.'**
  String get howToBulletBox;

  /// No description provided for @howToHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToHowTitle;

  /// No description provided for @howToStep1.
  ///
  /// In en, this message translates to:
  /// **'Pick an empty cell.'**
  String get howToStep1;

  /// No description provided for @howToStep2.
  ///
  /// In en, this message translates to:
  /// **'Look at its row, column, and box.'**
  String get howToStep2;

  /// No description provided for @howToStep3.
  ///
  /// In en, this message translates to:
  /// **'Enter only a number that does not break the rules.'**
  String get howToStep3;

  /// No description provided for @howToStep4.
  ///
  /// In en, this message translates to:
  /// **'Use notes when more than one possibility remains.'**
  String get howToStep4;

  /// No description provided for @howToStep5.
  ///
  /// In en, this message translates to:
  /// **'Keep going until the whole grid is complete.'**
  String get howToStep5;

  /// No description provided for @howToNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get howToNotesTitle;

  /// No description provided for @howToNotesBody.
  ///
  /// In en, this message translates to:
  /// **'Notes show every candidate digit for a cell and help you apply solving techniques.'**
  String get howToNotesBody;

  /// No description provided for @gameGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating puzzle…'**
  String get gameGenerating;

  /// No description provided for @gameGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate puzzle. Try again.'**
  String get gameGenerateFailed;

  /// No description provided for @gameTooManyMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many mistakes'**
  String get gameTooManyMistakesTitle;

  /// No description provided for @gameTooManyMistakesMessage.
  ///
  /// In en, this message translates to:
  /// **'You reached {mistakes} mistakes on {difficulty}. Do you want to continue playing?'**
  String gameTooManyMistakesMessage(int mistakes, String difficulty);

  /// No description provided for @gameContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get gameContinue;

  /// No description provided for @gameResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset puzzle?'**
  String get gameResetTitle;

  /// No description provided for @gameResetMessage.
  ///
  /// In en, this message translates to:
  /// **'This will clear all your answers and notes on this puzzle.'**
  String get gameResetMessage;

  /// No description provided for @gameReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get gameReset;

  /// No description provided for @gameNoHintsLeft.
  ///
  /// In en, this message translates to:
  /// **'No hints left ({used}/{limit}).'**
  String gameNoHintsLeft(int used, int limit);

  /// No description provided for @gameNoHintAvailable.
  ///
  /// In en, this message translates to:
  /// **'No hint available right now.'**
  String get gameNoHintAvailable;

  /// No description provided for @gameLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to menu?'**
  String get gameLeaveTitle;

  /// No description provided for @gameLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current progress on this puzzle will be lost.'**
  String get gameLeaveMessage;

  /// No description provided for @gameLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get gameLeave;

  /// No description provided for @gameCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gameCancel;

  /// No description provided for @gameHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get gameHint;

  /// No description provided for @gameHintWithCount.
  ///
  /// In en, this message translates to:
  /// **'Hint ({remaining})'**
  String gameHintWithCount(int remaining);

  /// No description provided for @gameHintDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get gameHintDismiss;

  /// No description provided for @gameHintLeftAfter.
  ///
  /// In en, this message translates to:
  /// **'Left after: {remaining}/{limit}'**
  String gameHintLeftAfter(int remaining, int limit);

  /// No description provided for @gameGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gameGotIt;

  /// No description provided for @gamePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get gamePaused;

  /// No description provided for @gameTapPlay.
  ///
  /// In en, this message translates to:
  /// **'Tap play to continue'**
  String get gameTapPlay;

  /// No description provided for @gameDiff.
  ///
  /// In en, this message translates to:
  /// **'Diff'**
  String get gameDiff;

  /// No description provided for @gameTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get gameTime;

  /// No description provided for @gameScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gameScore;

  /// No description provided for @gameErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get gameErrors;

  /// No description provided for @gameMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get gameMenu;

  /// No description provided for @gameWinTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get gameWinTitle;

  /// No description provided for @gameWinMessage.
  ///
  /// In en, this message translates to:
  /// **'You solved this puzzle. Great job!'**
  String get gameWinMessage;

  /// No description provided for @gameWinAction.
  ///
  /// In en, this message translates to:
  /// **'See summary'**
  String get gameWinAction;

  /// No description provided for @gameHintTechniqueValue.
  ///
  /// In en, this message translates to:
  /// **'{technique} · {value}'**
  String gameHintTechniqueValue(String technique, int value);

  /// No description provided for @summaryComplete.
  ///
  /// In en, this message translates to:
  /// **'Puzzle complete'**
  String get summaryComplete;

  /// No description provided for @summaryTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get summaryTime;

  /// No description provided for @summaryErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get summaryErrors;

  /// No description provided for @summaryMaxCombo.
  ///
  /// In en, this message translates to:
  /// **'Max combo'**
  String get summaryMaxCombo;

  /// No description provided for @summaryEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get summaryEfficiency;

  /// No description provided for @summaryBonuses.
  ///
  /// In en, this message translates to:
  /// **'Bonuses'**
  String get summaryBonuses;

  /// No description provided for @summaryCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get summaryCompletion;

  /// No description provided for @summaryNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get summaryNoNotes;

  /// No description provided for @summarySharePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get summarySharePreparing;

  /// No description provided for @summaryShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get summaryShare;

  /// No description provided for @summaryNextGame.
  ///
  /// In en, this message translates to:
  /// **'Next Game'**
  String get summaryNextGame;

  /// No description provided for @summaryHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get summaryHistory;

  /// No description provided for @summaryBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get summaryBackToMenu;

  /// No description provided for @summaryShareFailedSheet.
  ///
  /// In en, this message translates to:
  /// **'Could not open share sheet'**
  String get summaryShareFailedSheet;

  /// No description provided for @summaryShareFailedImage.
  ///
  /// In en, this message translates to:
  /// **'Could not share result image'**
  String get summaryShareFailedImage;

  /// No description provided for @summaryPoints.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get summaryPoints;

  /// No description provided for @summaryCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo'**
  String get summaryCombo;

  /// No description provided for @summaryScanDownload.
  ///
  /// In en, this message translates to:
  /// **'Scan to download'**
  String get summaryScanDownload;

  /// No description provided for @summaryScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get summaryScore;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Match history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed matches yet.'**
  String get historyEmpty;

  /// No description provided for @historyPlayedAt.
  ///
  /// In en, this message translates to:
  /// **'Played at'**
  String get historyPlayedAt;

  /// No description provided for @historyDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get historyDifficulty;

  /// No description provided for @historyScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get historyScore;

  /// No description provided for @historyTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get historyTime;

  /// No description provided for @historyMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get historyMistakes;

  /// No description provided for @historyBonuses.
  ///
  /// In en, this message translates to:
  /// **'Bonuses'**
  String get historyBonuses;

  /// No description provided for @historyMoves.
  ///
  /// In en, this message translates to:
  /// **'Scoring moves'**
  String get historyMoves;

  /// No description provided for @historyMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get historyMove;

  /// No description provided for @historyMoveManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get historyMoveManual;

  /// No description provided for @historyMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get historyMoveHint;

  /// No description provided for @historyMoveWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong move'**
  String get historyMoveWrong;

  /// No description provided for @historyBonusRowCompletion.
  ///
  /// In en, this message translates to:
  /// **'Row completion bonus'**
  String get historyBonusRowCompletion;

  /// No description provided for @historyBonusColCompletion.
  ///
  /// In en, this message translates to:
  /// **'Column completion bonus'**
  String get historyBonusColCompletion;

  /// No description provided for @historyBonusBoxCompletion.
  ///
  /// In en, this message translates to:
  /// **'Box completion bonus'**
  String get historyBonusBoxCompletion;

  /// No description provided for @historyBonusCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion bonus'**
  String get historyBonusCompletion;

  /// No description provided for @historyBonusNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes bonus'**
  String get historyBonusNoNotes;

  /// No description provided for @historyBonusEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency bonus'**
  String get historyBonusEfficiency;

  /// No description provided for @historyBonusTime.
  ///
  /// In en, this message translates to:
  /// **'Time bonus'**
  String get historyBonusTime;

  /// No description provided for @historyPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get historyPoints;

  /// No description provided for @historyRunningScore.
  ///
  /// In en, this message translates to:
  /// **'Running score'**
  String get historyRunningScore;

  /// No description provided for @historyCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo'**
  String get historyCombo;

  /// No description provided for @techniqueNakedSingle.
  ///
  /// In en, this message translates to:
  /// **'Naked Single'**
  String get techniqueNakedSingle;

  /// No description provided for @techniqueHiddenSingle.
  ///
  /// In en, this message translates to:
  /// **'Hidden Single'**
  String get techniqueHiddenSingle;

  /// No description provided for @techniqueNakedPair.
  ///
  /// In en, this message translates to:
  /// **'Naked Pair'**
  String get techniqueNakedPair;

  /// No description provided for @techniqueHiddenPair.
  ///
  /// In en, this message translates to:
  /// **'Hidden Pair'**
  String get techniqueHiddenPair;

  /// No description provided for @techniquePointingPair.
  ///
  /// In en, this message translates to:
  /// **'Pointing Pair'**
  String get techniquePointingPair;

  /// No description provided for @techniqueClaimingPair.
  ///
  /// In en, this message translates to:
  /// **'Claiming Pair'**
  String get techniqueClaimingPair;

  /// No description provided for @techniqueNakedTriple.
  ///
  /// In en, this message translates to:
  /// **'Naked Triple'**
  String get techniqueNakedTriple;

  /// No description provided for @techniqueHiddenTriple.
  ///
  /// In en, this message translates to:
  /// **'Hidden Triple'**
  String get techniqueHiddenTriple;

  /// No description provided for @techniqueXWing.
  ///
  /// In en, this message translates to:
  /// **'X-Wing'**
  String get techniqueXWing;

  /// No description provided for @techniqueSwordfish.
  ///
  /// In en, this message translates to:
  /// **'Swordfish'**
  String get techniqueSwordfish;

  /// No description provided for @techniqueXyWing.
  ///
  /// In en, this message translates to:
  /// **'XY-Wing'**
  String get techniqueXyWing;

  /// No description provided for @techniqueXyChain.
  ///
  /// In en, this message translates to:
  /// **'XY-Chain'**
  String get techniqueXyChain;

  /// No description provided for @techniqueColoring.
  ///
  /// In en, this message translates to:
  /// **'Coloring'**
  String get techniqueColoring;

  /// No description provided for @techniqueAic.
  ///
  /// In en, this message translates to:
  /// **'AIC'**
  String get techniqueAic;

  /// No description provided for @hintNakedSingle.
  ///
  /// In en, this message translates to:
  /// **'Even without notes, checking row {row}, column {col}, and its 3x3 box leaves only one valid value here: {value}.'**
  String hintNakedSingle(int row, int col, int value);

  /// No description provided for @hintHiddenSingleRow.
  ///
  /// In en, this message translates to:
  /// **'In row {row}, digit {value} appears as a candidate in only one position: column {col}. So this cell must be {value}.'**
  String hintHiddenSingleRow(int row, int col, int value);

  /// No description provided for @hintHiddenSingleCol.
  ///
  /// In en, this message translates to:
  /// **'In column {col}, digit {value} appears as a candidate in only one position: row {row}. So this cell must be {value}.'**
  String hintHiddenSingleCol(int row, int col, int value);

  /// No description provided for @hintHiddenSingleBox.
  ///
  /// In en, this message translates to:
  /// **'In this 3x3 box, digit {value} can go in only one place: row {row}, column {col}.'**
  String hintHiddenSingleBox(int row, int col, int value);

  /// No description provided for @hintHiddenSingleCell.
  ///
  /// In en, this message translates to:
  /// **'The digit {value} has only one possible place here (row {row}, column {col}).'**
  String hintHiddenSingleCell(int row, int col, int value);

  /// No description provided for @hintNakedPair.
  ///
  /// In en, this message translates to:
  /// **'A naked pair removes related candidates in this grid state. After those eliminations, row {row}, column {col} resolves to {value}.'**
  String hintNakedPair(int row, int col, int value);

  /// No description provided for @hintHiddenPair.
  ///
  /// In en, this message translates to:
  /// **'A hidden pair narrows candidates in the unit. With those reductions, row {row}, column {col} must be {value}.'**
  String hintHiddenPair(int row, int col, int value);

  /// No description provided for @hintPointingPair.
  ///
  /// In en, this message translates to:
  /// **'A pointing pair removes candidates outside the box. After that elimination, row {row}, column {col} must be {value}.'**
  String hintPointingPair(int row, int col, int value);

  /// No description provided for @hintClaimingPair.
  ///
  /// In en, this message translates to:
  /// **'A claiming pair removes conflicting candidates in the related box. Then row {row}, column {col} resolves to {value}.'**
  String hintClaimingPair(int row, int col, int value);

  /// No description provided for @hintNakedTriple.
  ///
  /// In en, this message translates to:
  /// **'A naked triple removes conflicting candidates from peer cells. After that, row {row}, column {col} must be {value}.'**
  String hintNakedTriple(int row, int col, int value);

  /// No description provided for @hintHiddenTriple.
  ///
  /// In en, this message translates to:
  /// **'A hidden triple tightens candidate sets in the unit. With those reductions, row {row}, column {col} must be {value}.'**
  String hintHiddenTriple(int row, int col, int value);

  /// No description provided for @hintXWing.
  ///
  /// In en, this message translates to:
  /// **'An X-Wing pattern eliminates matching candidates across lines. After that step, row {row}, column {col} resolves to {value}.'**
  String hintXWing(int row, int col, int value);

  /// No description provided for @hintSwordfish.
  ///
  /// In en, this message translates to:
  /// **'A Swordfish pattern removes linked candidates across multiple lines. Then row {row}, column {col} resolves to {value}.'**
  String hintSwordfish(int row, int col, int value);

  /// No description provided for @hintXyWing.
  ///
  /// In en, this message translates to:
  /// **'An XY-Wing elimination removes inconsistent candidate combinations. Then {value} is the only option at row {row}, column {col}.'**
  String hintXyWing(int row, int col, int value);

  /// No description provided for @hintXyChain.
  ///
  /// In en, this message translates to:
  /// **'An XY-Chain elimination reduces connected candidate paths. Then {value} is the only option at row {row}, column {col}.'**
  String hintXyChain(int row, int col, int value);

  /// No description provided for @hintColoring.
  ///
  /// In en, this message translates to:
  /// **'Coloring logic removes incompatible candidates. After that, row {row}, column {col} must be {value}.'**
  String hintColoring(int row, int col, int value);

  /// No description provided for @hintAic.
  ///
  /// In en, this message translates to:
  /// **'An alternating inference chain eliminates conflicting candidates. In the resulting state, row {row}, column {col} resolves to {value}.'**
  String hintAic(int row, int col, int value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

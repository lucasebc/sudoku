// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Sudoku';

  @override
  String get menuTagline => 'Desafie a lógica. Complete a grade.';

  @override
  String get menuPlay => 'Jogar';

  @override
  String get menuHowToPlay => 'Como jogar';

  @override
  String get menuHistory => 'Jogos e historico';

  @override
  String get menuThemeLight => 'Tema claro';

  @override
  String get menuThemeDark => 'Tema escuro';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get menuLangEn => 'EN';

  @override
  String get menuLangPt => 'PT';

  @override
  String get menuChooseDifficulty => 'Escolha a dificuldade';

  @override
  String get menuPuzzleGeneratingHint => 'O puzzle será gerado em seguida.';

  @override
  String get menuGeneratingPuzzle => 'Gerando puzzle…';

  @override
  String get menuGenerateFailed =>
      'Não foi possível gerar o puzzle. Tente de novo.';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Médio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyExpert => 'Especialista';

  @override
  String get difficultyExtreme => 'Extremo';

  @override
  String get howToTitle => 'Como jogar';

  @override
  String get howToWhatIsTitle => 'O que é Sudoku?';

  @override
  String get howToWhatIsBody =>
      'Sudoku é um quebra-cabeça lógico em uma grade 9×9 dividida em 9 quadrantes 3×3.';

  @override
  String get howToObjective => 'Objetivo:';

  @override
  String get howToBulletFill =>
      'Preencher todas as células com números de 1 a 9.';

  @override
  String get howToBulletRow =>
      'Cada linha deve conter todos os números de 1 a 9 sem repetição.';

  @override
  String get howToBulletCol =>
      'Cada coluna deve conter todos os números de 1 a 9 sem repetição.';

  @override
  String get howToBulletBox =>
      'Cada quadrante 3×3 deve conter todos os números de 1 a 9 sem repetição.';

  @override
  String get howToHowTitle => 'Como jogar';

  @override
  String get howToStep1 => 'Escolha uma célula vazia.';

  @override
  String get howToStep2 => 'Analise a linha, coluna e quadrante.';

  @override
  String get howToStep3 => 'Insira apenas um número que não viole as regras.';

  @override
  String get howToStep4 =>
      'Utilize rascunhos quando houver mais de uma possibilidade.';

  @override
  String get howToStep5 => 'Continue até completar toda a grade.';

  @override
  String get howToNotesTitle => 'Rascunhos';

  @override
  String get howToNotesBody =>
      'Os rascunhos representam todos os candidatos possíveis para uma célula e ajudam a aplicar técnicas de resolução.';

  @override
  String get gameGenerating => 'Gerando puzzle…';

  @override
  String get gameGenerateFailed =>
      'Não foi possível gerar o puzzle. Tente de novo.';

  @override
  String get gameTooManyMistakesTitle => 'Muitos erros';

  @override
  String gameTooManyMistakesMessage(int mistakes, String difficulty) {
    return 'Você atingiu $mistakes erros em $difficulty. Deseja continuar jogando?';
  }

  @override
  String get gameContinue => 'Continuar';

  @override
  String get gameResetTitle => 'Reiniciar puzzle?';

  @override
  String get gameResetMessage =>
      'Isso apagará todas as suas respostas e rascunhos neste puzzle.';

  @override
  String get gameReset => 'Reiniciar';

  @override
  String gameNoHintsLeft(int used, int limit) {
    return 'Sem dicas restantes ($used/$limit).';
  }

  @override
  String get gameNoHintAvailable => 'Nenhuma dica disponível no momento.';

  @override
  String get gameLeaveTitle => 'Voltar ao menu?';

  @override
  String get gameLeaveMessage =>
      'Seu progresso atual neste puzzle será perdido.';

  @override
  String get gameLeave => 'Sair';

  @override
  String get gameCancel => 'Cancelar';

  @override
  String get gameHint => 'Dica';

  @override
  String gameHintWithCount(int remaining) {
    return 'Dica ($remaining)';
  }

  @override
  String get gameHintDismiss => 'Fechar';

  @override
  String gameHintLeftAfter(int remaining, int limit) {
    return 'Restam depois: $remaining/$limit';
  }

  @override
  String get gameGotIt => 'Entendi';

  @override
  String get gamePaused => 'Pausado';

  @override
  String get gameTapPlay => 'Toque em play para continuar';

  @override
  String get gameDiff => 'Dif.';

  @override
  String get gameTime => 'Tempo';

  @override
  String get gameScore => 'Pontos';

  @override
  String get gameErrors => 'Erros';

  @override
  String get gameMenu => 'Menu';

  @override
  String get gameWinTitle => 'Parabéns!';

  @override
  String get gameWinMessage => 'Você concluiu este puzzle. Excelente trabalho!';

  @override
  String get gameWinAction => 'Ver sumário';

  @override
  String gameHintTechniqueValue(String technique, int value) {
    return '$technique · $value';
  }

  @override
  String get summaryComplete => 'Puzzle completo';

  @override
  String get summaryTime => 'Tempo';

  @override
  String get summaryErrors => 'Erros';

  @override
  String get summaryMaxCombo => 'Combo máx.';

  @override
  String get summaryEfficiency => 'Eficiência';

  @override
  String get summaryBonuses => 'Bônus';

  @override
  String get summaryCompletion => 'Conclusão';

  @override
  String get summaryNoNotes => 'Sem rascunhos';

  @override
  String get summarySharePreparing => 'Preparando…';

  @override
  String get summaryShare => 'Compartilhar';

  @override
  String get summaryNextGame => 'Próximo jogo';

  @override
  String get summaryHistory => 'Ver historico';

  @override
  String get summaryBackToMenu => 'Voltar ao menu';

  @override
  String get summaryShareFailedSheet =>
      'Não foi possível abrir o compartilhamento';

  @override
  String get summaryShareFailedImage =>
      'Não foi possível compartilhar a imagem';

  @override
  String get summaryPoints => 'pontos';

  @override
  String get summaryCombo => 'Combo';

  @override
  String get summaryScanDownload => 'Escaneie para baixar';

  @override
  String get summaryScore => 'Pontuação';

  @override
  String get historyTitle => 'Historico de partidas';

  @override
  String get historyEmpty => 'Ainda nao ha partidas concluidas.';

  @override
  String get historyPlayedAt => 'Jogado em';

  @override
  String get historyDifficulty => 'Dificuldade';

  @override
  String get historyScore => 'Pontuacao';

  @override
  String get historyTime => 'Tempo';

  @override
  String get historyMistakes => 'Erros';

  @override
  String get historyBonuses => 'Bonus';

  @override
  String get historyMoves => 'Jogadas com pontos';

  @override
  String get historyMove => 'Jogada';

  @override
  String get historyMoveManual => 'Manual';

  @override
  String get historyMoveHint => 'Dica';

  @override
  String get historyMoveWrong => 'Jogada errada';

  @override
  String get historyBonusRowCompletion => 'Bonus por completar linha';

  @override
  String get historyBonusColCompletion => 'Bonus por completar coluna';

  @override
  String get historyBonusBoxCompletion => 'Bonus por completar quadrante';

  @override
  String get historyBonusCompletion => 'Bonus de conclusao';

  @override
  String get historyBonusNoNotes => 'Bonus sem rascunhos';

  @override
  String get historyBonusEfficiency => 'Bonus de eficiencia';

  @override
  String get historyBonusTime => 'Bonus de tempo';

  @override
  String get historyPoints => 'Pontos';

  @override
  String get historyRunningScore => 'Pontuacao acumulada';

  @override
  String get historyCombo => 'Combo';

  @override
  String get techniqueNakedSingle => 'Unico candidato';

  @override
  String get techniqueHiddenSingle => 'Unico oculto';

  @override
  String get techniqueNakedPair => 'Par nu';

  @override
  String get techniqueHiddenPair => 'Par oculto';

  @override
  String get techniquePointingPair => 'Par apontado';

  @override
  String get techniqueClaimingPair => 'Par de restricao';

  @override
  String get techniqueNakedTriple => 'Tripla nua';

  @override
  String get techniqueHiddenTriple => 'Tripla oculta';

  @override
  String get techniqueXWing => 'X-Wing';

  @override
  String get techniqueSwordfish => 'Swordfish';

  @override
  String get techniqueXyWing => 'XY-Wing';

  @override
  String get techniqueXyChain => 'XY-Chain';

  @override
  String get techniqueColoring => 'Coloring';

  @override
  String get techniqueAic => 'AIC';

  @override
  String hintNakedSingle(int row, int col, int value) {
    return 'Mesmo sem marcar rascunhos, ao analisar linha $row, coluna $col e quadrante, so $value pode entrar nesta celula.';
  }

  @override
  String hintHiddenSingleRow(int row, int col, int value) {
    return 'Na linha $row, o numero $value aparece como candidato em apenas uma posicao: coluna $col. Portanto, esta celula deve ser $value.';
  }

  @override
  String hintHiddenSingleCol(int row, int col, int value) {
    return 'Na coluna $col, o numero $value aparece como candidato em apenas uma posicao: linha $row. Portanto, esta celula deve ser $value.';
  }

  @override
  String hintHiddenSingleBox(int row, int col, int value) {
    return 'Neste quadrante 3x3, o numero $value so pode ficar em uma posicao: linha $row, coluna $col.';
  }

  @override
  String hintHiddenSingleCell(int row, int col, int value) {
    return 'Para esta celula (linha $row, coluna $col), apenas o numero $value permanece valido.';
  }

  @override
  String hintNakedPair(int row, int col, int value) {
    return 'A tecnica de par nu elimina candidatos relacionados. Depois dessas eliminacoes, a celula da linha $row, coluna $col fica com $value.';
  }

  @override
  String hintHiddenPair(int row, int col, int value) {
    return 'A tecnica de par oculto restringe os candidatos da unidade. Com isso, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintPointingPair(int row, int col, int value) {
    return 'O par apontado elimina candidatos fora do quadrante. Apos essa eliminacao, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintClaimingPair(int row, int col, int value) {
    return 'O par de restricao elimina candidatos no quadrante correspondente. Com isso, a celula da linha $row, coluna $col fica definida como $value.';
  }

  @override
  String hintNakedTriple(int row, int col, int value) {
    return 'A tecnica de tripla nua remove candidatos conflitantes. Depois disso, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintHiddenTriple(int row, int col, int value) {
    return 'A tecnica de tripla oculta restringe os candidatos restantes. Com isso, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintXWing(int row, int col, int value) {
    return 'O padrao X-Wing elimina candidatos equivalentes em outras casas. Apos essa etapa, a celula da linha $row, coluna $col fica com $value.';
  }

  @override
  String hintSwordfish(int row, int col, int value) {
    return 'O padrao Swordfish elimina candidatos em cadeia. Depois dessas eliminacoes, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintXyWing(int row, int col, int value) {
    return 'A eliminacao por XY-Wing remove combinacoes invalidas. Com isso, $value vira a unica opcao na linha $row, coluna $col.';
  }

  @override
  String hintXyChain(int row, int col, int value) {
    return 'A eliminacao por XY-Chain reduz os candidatos conectados. Depois disso, $value e a unica opcao na linha $row, coluna $col.';
  }

  @override
  String hintColoring(int row, int col, int value) {
    return 'A tecnica de coloracao remove candidatos inconsistentes. Com isso, a celula da linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintAic(int row, int col, int value) {
    return 'A cadeia de inferencia alternada elimina candidatos conflitantes. Ao final, a celula da linha $row, coluna $col fica com $value.';
  }
}

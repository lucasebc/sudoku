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
  String get techniqueNakedSingle => 'Naked Single';

  @override
  String get techniqueHiddenSingle => 'Hidden Single';

  @override
  String get techniqueNakedPair => 'Naked Pair';

  @override
  String get techniqueHiddenPair => 'Hidden Pair';

  @override
  String get techniquePointingPair => 'Pointing Pair';

  @override
  String get techniqueClaimingPair => 'Claiming Pair';

  @override
  String get techniqueNakedTriple => 'Naked Triple';

  @override
  String get techniqueHiddenTriple => 'Hidden Triple';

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
    return 'Olhando a linha $row, coluna $col: todo outro dígito já está descartado pela linha, coluna ou quadrante. A única possibilidade que resta é $value.';
  }

  @override
  String hintHiddenSingleRow(int row, int col, int value) {
    return 'Na linha $row, o dígito $value cabe em apenas uma célula vazia (linha $row, coluna $col). Portanto essa célula deve ser $value.';
  }

  @override
  String hintHiddenSingleCol(int row, int col, int value) {
    return 'Na coluna $col, o dígito $value cabe em apenas uma célula vazia (linha $row, coluna $col). Portanto essa célula deve ser $value.';
  }

  @override
  String hintHiddenSingleBox(int row, int col, int value) {
    return 'Neste quadrante 3×3, o dígito $value cabe em apenas uma célula vazia (linha $row, coluna $col). Portanto essa célula deve ser $value.';
  }

  @override
  String hintHiddenSingleCell(int row, int col, int value) {
    return 'O dígito $value tem apenas um lugar possível aqui (linha $row, coluna $col).';
  }

  @override
  String hintNakedPair(int row, int col, int value) {
    return 'Um par nu em outro lugar força $value na linha $row, coluna $col.';
  }

  @override
  String hintHiddenPair(int row, int col, int value) {
    return 'Um par oculto reduz as opções, então a linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintPointingPair(int row, int col, int value) {
    return 'Um par apontando no quadrante elimina outras opções, deixando $value na linha $row, coluna $col.';
  }

  @override
  String hintClaimingPair(int row, int col, int value) {
    return 'Um par reivindicando na linha elimina outras opções, deixando $value na linha $row, coluna $col.';
  }

  @override
  String hintNakedTriple(int row, int col, int value) {
    return 'Um trio nu limpa candidatos, então a linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintHiddenTriple(int row, int col, int value) {
    return 'Um trio oculto limpa candidatos, então a linha $row, coluna $col deve ser $value.';
  }

  @override
  String hintXWing(int row, int col, int value) {
    return 'Um padrão X-Wing neste dígito deixa $value apenas na linha $row, coluna $col.';
  }

  @override
  String hintSwordfish(int row, int col, int value) {
    return 'Um padrão Swordfish neste dígito deixa $value apenas na linha $row, coluna $col.';
  }

  @override
  String hintXyWing(int row, int col, int value) {
    return 'Uma eliminação XY-Wing deixa $value como única opção na linha $row, coluna $col.';
  }

  @override
  String hintXyChain(int row, int col, int value) {
    return 'Uma eliminação XY-Chain deixa $value como única opção na linha $row, coluna $col.';
  }

  @override
  String hintColoring(int row, int col, int value) {
    return 'A lógica de coloração elimina os outros candidatos, então a linha $row, coluna $col é $value.';
  }

  @override
  String hintAic(int row, int col, int value) {
    return 'Uma cadeia de inferência alternada deixa $value na linha $row, coluna $col.';
  }
}

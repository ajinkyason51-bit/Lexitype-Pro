enum Difficulty { easy, medium, hard }

class ExamPassage {
  final String id;
  final String title;
  final String content;
  final int targetWpm;
  final Difficulty difficulty;

  const ExamPassage({
    required this.id,
    required this.title,
    required this.content,
    required this.targetWpm,
    required this.difficulty,
  });
}

class TypingResult {
  final String passageTitle;
  final int totalSourceKeystrokes;
  final int grossKeystrokes;
  final int totalWordsTyped;
  final int wrongWords;
  final int omittedWords;
  final double grossWpm;
  final double netWpm;
  final double accuracy;
  final double marksDeducted;
  final double marksObtained;
  final int timeTakenSeconds;

  const TypingResult({
    required this.passageTitle,
    required this.totalSourceKeystrokes,
    required this.grossKeystrokes,
    required this.totalWordsTyped,
    required this.wrongWords,
    required this.omittedWords,
    required this.grossWpm,
    required this.netWpm,
    required this.accuracy,
    required this.marksDeducted,
    required this.marksObtained,
    required this.timeTakenSeconds,
  });
}

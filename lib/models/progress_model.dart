class ProgressModel {
  final String date;
  final double grossWpm;
  final double netWpm;
  final double accuracy;

  ProgressModel({
    required this.date,
    required this.grossWpm,
    required this.netWpm,
    required this.accuracy,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'grossWpm': grossWpm,
      'netWpm': netWpm,
      'accuracy': accuracy,
    };
  }

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      date: json['date'],
      grossWpm: json['grossWpm'],
      netWpm: json['netWpm'],
      accuracy: json['accuracy'],
    );
  }
}

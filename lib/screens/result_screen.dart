import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/typing_provider.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(typingSessionProvider);

    // 1. Calculate time variables safely
    final int secondsSpent = 600 - sessionState.timeRemaining;
    final double minutesSpent = secondsSpent > 0 ? (secondsSpent / 60) : 0.016;

    // 2. Gross speed calculations (5 Keystrokes = 1 Word)
    final double grossWords = sessionState.grossKeystrokes / 5;
    final int grossWpm = (grossWords / minutesSpent).round();

    // 3. Count precise character mistakes
    int mistakes = 0;
    final String originalText = sessionState.selectedPassage?.content ?? "";
    final String userTypedText = sessionState.input;

    for (int i = 0; i < userTypedText.length; i++) {
      if (i < originalText.length) {
        if (userTypedText[i] != originalText[i]) {
          mistakes++;
        }
      } else {
        mistakes++; // Extra characters typed past total length count as mistakes
      }
    }

    // 4. Net Speed metrics calculations
    double netWords = grossWords - mistakes;
    if (netWords < 0) netWords = 0;
    final int netWpm = (netWords / minutesSpent).round();

    // 5. Accuracy tracking percentages
    final double accuracy = sessionState.grossKeystrokes > 0
        ? (((sessionState.grossKeystrokes - mistakes) /
                      sessionState.grossKeystrokes) *
                  100)
              .clamp(0, 100)
        : 0.0;

    // 6. Final High Court Scoring Matrix (20 Marks base, losing 0.25 marks per error)
    double calculatedMarks =
        20.0 -
        (sessionState.wrongWords * 0.25) -
        (sessionState.omittedWords * 0.50);
    if (calculatedMarks < 0) calculatedMarks = 0.0;
    final bool hasPassedExam = calculatedMarks >= 10.0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Evaluation Summary Report",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 600,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: hasPassedExam ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasPassedExam ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        hasPassedExam
                            ? "EXAM STATUS: PASSED"
                            : "EXAM STATUS: FAILED",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: hasPassedExam
                              ? Colors.green[800]
                              : Colors.red[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasPassedExam
                            ? "Minimum passing threshold secured."
                            : "Marks are below the required 10.0 benchmark.",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Table(
                  border: TableBorder.symmetric(
                    inside: BorderSide(color: Colors.grey[200]!),
                  ),
                  children: [
                    _buildMetricRow("Gross Speed", "$grossWpm WPM"),
                    _buildMetricRow("Net Speed", "$netWpm WPM"),
                    _buildMetricRow(
                      "Accuracy Rate",
                      "${accuracy.toStringAsFixed(1)}%",
                    ),
                    _buildMetricRow(
                      "Total Keystrokes Inputted",
                      "${sessionState.grossKeystrokes}",
                    ),
                    _buildMetricRow(
                      "Character Errors",
                      "$mistakes wrong characters",
                    ),
                    _buildMetricRow(
                      "Backspaces Intercepted",
                      "${sessionState.backspaceCount}",
                    ),
                    _buildMetricRow(
                      "Time Spent Running",
                      "${(secondsSpent ~/ 60)}m ${(secondsSpent % 60)}s",
                    ),
                    _buildMetricRow(
                      "Final Evaluation Marks",
                      "${calculatedMarks.toStringAsFixed(2)} / 20.00",
                      isBold: true,
                    ),
                    _buildMetricRow(
                      "Wrong Words",
                      "${sessionState.wrongWords}",
                    ),

                    _buildMetricRow(
                      "Omitted Words",
                      "${sessionState.omittedWords}",
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    ref.read(typingSessionProvider.notifier).resetSession();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "CLOSE EVALUATION SUMMARY",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TableRow _buildMetricRow(String label, String value, {bool isBold = false}) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class PassageViewer extends StatelessWidget {
  final String referenceText;
  final String currentInput;

  const PassageViewer({
    super.key,
    required this.referenceText,
    required this.currentInput,
  });

  @override
  Widget build(BuildContext context) {
    List<TextSpan> spans = [];

    for (int i = 0; i < referenceText.length; i++) {
      Color charColor = Colors.black87;
      FontWeight fontWeight = FontWeight.normal;

      if (i < currentInput.length) {
        charColor = (currentInput[i] == referenceText[i])
            ? Colors.green[700]!
            : Colors.red[700]!;
      } else if (i == currentInput.length) {
        charColor = Theme.of(context).primaryColor;
        fontWeight = FontWeight.bold;
      }

      spans.add(
        TextSpan(
          text: referenceText[i],
          style: TextStyle(
            color: charColor,
            fontWeight: fontWeight,
            fontSize: 20,
            fontFamily: 'Courier',
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: SingleChildScrollView(
          child: RichText(text: TextSpan(children: spans)),
        ),
      ),
    );
  }
}

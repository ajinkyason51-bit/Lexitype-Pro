import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/typing_provider.dart';
import 'login_screen.dart';
import 'result_screen.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(typingSessionProvider);
    final notifier = ref.read(typingSessionProvider.notifier);

    return FocusScope(
      autofocus: true,
      onFocusChange: (hasFocus) => notifier.updateFocus(hasFocus),
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text("LexiType Pro"),

          actions: [
            IconButton(
              icon: const Icon(Icons.logout),

              onPressed: () async {
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Logout"),
                      content: const Text("Are you sure you want to logout?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text("Cancel"),
                        ),

                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: const Text("Logout"),
                        ),
                      ],
                    );
                  },
                );
                if (!mounted) return;

                if (shouldLogout == true) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            Row(
              children: [
                // LEFT SIDEBAR PANELS
                Container(
                  width: 320,
                  color: const Color(0xFF0F172A),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "EXAMINATION ENTRIES",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (sessionState.availablePassages.isEmpty)
                        const Expanded(
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: sessionState.availablePassages.length,
                            itemBuilder: (context, index) {
                              final passage =
                                  sessionState.availablePassages[index];
                              final isSelected =
                                  sessionState.selectedPassage?.id ==
                                  passage.id;

                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF334155)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ListTile(
                                  title: Text(
                                    passage.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "Official Court Examination Passage",
                                    style: TextStyle(
                                      color: Colors.blueGrey[200],
                                      fontSize: 11,
                                    ),
                                  ),
                                  onTap: () {
                                    notifier.selectPassage(passage);
                                    _textController.value =
                                        TextEditingValue.empty;
                                    _focusNode.requestFocus();
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      const Divider(color: Colors.blueGrey),
                      const SizedBox(height: 8),

                      // FIXED RESET BUTTON
                      ElevatedButton.icon(
                        onPressed: () {
                          // Cleaned up syntax tracking using notifier instance directly
                          notifier.resetSession();
                          _textController.value = TextEditingValue.empty;
                          _focusNode.requestFocus();
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text(
                          "RESET ACTIVE EXAM",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber[700],
                          foregroundColor: Colors.black87,
                          minimumSize: const Size(double.infinity, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTelemetryRow(
                        "Gross Keystrokes",
                        "${sessionState.grossKeystrokes}",
                      ),
                      _buildTelemetryRow(
                        "Backspace Invasions",

                        "${sessionState.backspaceCount}",
                      ),
                      _buildTelemetryRow(
                        "Passage Words",
                        "${sessionState.selectedPassage?.content.split(' ').length ?? 0}",
                      ),

                      _buildTelemetryRow(
                        "Typed Words",
                        "${sessionState.totalWordsTyped}",
                      ),

                      _buildTelemetryRow(
                        "Wrong Words",
                        "${sessionState.wrongWords}",
                      ),

                      _buildTelemetryRow(
                        "Accuracy",
                        "${sessionState.accuracy.toStringAsFixed(1)}%",
                      ),

                      _buildTelemetryRow(
                        "Correct Words",
                        "${sessionState.correctWords}",
                      ),

                      _buildTelemetryRow(
                        "Correct Keystrokes",
                        "${sessionState.correctKeystrokes}",
                      ),

                      _buildTelemetryRow(
                        "Incorrect Keystrokes",
                        "${sessionState.incorrectKeystrokes}",
                      ),

                      _buildTelemetryRow(
                        "Final Marks",
                        sessionState.finalMarks.toStringAsFixed(2),
                      ),

                      _buildTelemetryRow(
                        "Result",
                        sessionState.isPassed ? "PASS" : "FAIL",
                      ),

                      _buildTelemetryRow(
                        "Live Count",
                        "${sessionState.totalWordsTyped} / ${sessionState.selectedPassage?.content.split(RegExp(r'\s+')).length ?? 0}",
                      ),

                      const SizedBox(height: 10),

                      CheckboxListTile(
                        title: const Text(
                          "Disable Backspace",
                          style: TextStyle(color: Colors.white),
                        ),

                        value: sessionState.disableBackspace,

                        onChanged: (value) {
                          notifier.toggleBackspace(value ?? false);
                        },

                        controlAffinity: ListTileControlAffinity.leading,

                        activeColor: Colors.amber,
                      ),
                      CheckboxListTile(
                        title: const Text(
                          "Hide Passage",
                          style: TextStyle(color: Colors.white),
                        ),

                        value: sessionState.hidePassage,

                        onChanged: (value) {
                          notifier.togglePassage(value ?? false);
                        },

                        controlAffinity: ListTileControlAffinity.leading,

                        activeColor: Colors.amber,
                      ),
                    ],
                  ),
                ),

                // MAIN CENTRAL EXAM SHEET CANVAS
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sessionState.selectedPassage?.title ??
                                      "Loading Document...",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const Text(
                                  "Rules Enforced: Backspace Blocked (Rule 3) • 0.25 Error Penalty (Rule 5)",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "TIME: ${_formatTime(sessionState.timeRemaining)}",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                ElevatedButton(
                                  onPressed:
                                      sessionState.status == SessionStatus.idle
                                      ? null
                                      : () {
                                          notifier.completeSession();
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const ResultScreen(),
                                            ),
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 18,
                                    ),
                                  ),
                                  child: const Text(
                                    "SUBMIT TEST",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),

                            _buildMetricCard(
                              "Gross WPM",
                              sessionState.grossWpm.toStringAsFixed(1),
                            ),

                            const SizedBox(width: 10),

                            _buildMetricCard(
                              "Net WPM",
                              sessionState.netWpm.toStringAsFixed(1),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              if (!sessionState.hidePassage)
                                Expanded(
                                  child: _buildPassageViewer(
                                    sessionState.selectedPassage?.content ??
                                        "Selecting passage...",

                                    sessionState.input,

                                    sessionState,
                                  ),
                                ),
                              const SizedBox(height: 20),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _textController,
                                    focusNode: _focusNode,
                                    maxLines: null,
                                    autofocus: true,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    spellCheckConfiguration:
                                        SpellCheckConfiguration.disabled(),
                                    enableInteractiveSelection: false,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'Courier',
                                      letterSpacing: 1.2,
                                      height: 1.6,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText:
                                          "Click here and begin typing to auto-start the examination timer interface...",
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.all(20),
                                    ),
                                    inputFormatters: [
                                      TextInputFormatter.withFunction((
                                        oldValue,
                                        newValue,
                                      ) {
                                        if (sessionState.disableBackspace &&
                                            newValue.text.length <
                                                oldValue.text.length) {
                                          HapticFeedback.lightImpact();

                                          notifier.processInput(
                                            oldValue.text,
                                            true,
                                          );
                                          return oldValue;
                                        }
                                        return newValue;
                                      }),
                                    ],
                                    onChanged: (value) {
                                      notifier.processInput(value, false);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // APP FOCUS OVERLAY COVER PACK
            if (!sessionState.isWindowFocused &&
                sessionState.status == SessionStatus.active)
              Container(
                color: Colors.black.withOpacity(0.85),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 80,
                        color: Colors.amber,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "EXAM FOCUS INTERRUPTION!",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Click back within the window canvas to resume test activities.",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => _focusNode.requestFocus(),
                        child: const Text("Restore Interface Focus"),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassageViewer(
    String referenceText,
    String currentInput,
    TypingSessionState sessionState,
  ) {
    List<TextSpan> spans = [];
    for (int i = 0; i < referenceText.length; i++) {
      Color c = Colors.black87;
      FontWeight fw = FontWeight.normal;
      TextDecoration dec = TextDecoration.none;

      if (sessionState.status == SessionStatus.finished &&
          i < currentInput.length) {
        c = (currentInput[i] == referenceText[i])
            ? const Color(0xFF15803D)
            : const Color(0xFFB91C1C);
        if (currentInput[i] != referenceText[i]) dec = TextDecoration.underline;
      } else if (i == currentInput.length) {
        c = Colors.blue[800]!;
        fw = FontWeight.bold;
      }
      spans.add(
        TextSpan(
          text: referenceText[i],
          style: TextStyle(color: c, fontWeight: fw, decoration: dec),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: SingleChildScrollView(
        child: RichText(
          text: TextSpan(
            children: spans,
            style: const TextStyle(
              fontSize: 19,
              fontFamily: 'Courier',
              height: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildMetricCard(String title, String value) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
      ],
    ),
    child: Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Passage {
  final String id;
  final String title;
  final String content;

  Passage({required this.id, required this.title, required this.content});
}

enum SessionStatus { idle, active, finished }

class TypingSessionState {
  final List<Passage> availablePassages;
  final Passage? selectedPassage;
  final String input;
  final int timeRemaining;
  final int grossKeystrokes;
  final int backspaceCount;
  final SessionStatus status;
  final bool isWindowFocused;
  final int wrongWords;
  final int omittedWords;
  final double grossWpm;
  final double netWpm;
  final double accuracy;
  final int totalWordsTyped;
  final int correctWords;
  final double finalMarks;
  final bool isPassed;
  final int correctKeystrokes;
  final int incorrectKeystrokes;
  final bool disableBackspace;
  final bool hidePassage;

  TypingSessionState({
    this.availablePassages = const [],
    this.selectedPassage,
    this.input = '',
    this.timeRemaining = 600, // 10 minutes (600 seconds)
    this.grossKeystrokes = 0,
    this.backspaceCount = 0,
    this.status = SessionStatus.idle,
    this.isWindowFocused = true,
    this.wrongWords = 0,
    this.omittedWords = 0,
    this.grossWpm = 0,
    this.netWpm = 0,
    this.accuracy = 100,
    this.totalWordsTyped = 0,
    this.correctWords = 0,
    this.finalMarks = 0,
    this.isPassed = false,
    this.correctKeystrokes = 0,
    this.incorrectKeystrokes = 0,
    this.disableBackspace = false,
    this.hidePassage = false,
  });

  TypingSessionState copyWith({
    List<Passage>? availablePassages,
    Passage? selectedPassage,
    String? input,
    int? timeRemaining,
    int? grossKeystrokes,
    int? backspaceCount,
    SessionStatus? status,
    bool? isWindowFocused,
    int? wrongWords,
    int? omittedWords,
    double? grossWpm,
    double? netWpm,
    double? accuracy,
    int? totalWordsTyped,
    int? correctWords,
    double? finalMarks,
    bool? isPassed,
    int? correctKeystrokes,
    int? incorrectKeystrokes,
    bool? disableBackspace,
    bool? hidePassage,
  }) {
    return TypingSessionState(
      availablePassages: availablePassages ?? this.availablePassages,
      selectedPassage: selectedPassage ?? this.selectedPassage,
      input: input ?? this.input,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      grossKeystrokes: grossKeystrokes ?? this.grossKeystrokes,
      backspaceCount: backspaceCount ?? this.backspaceCount,
      status: status ?? this.status,
      isWindowFocused: isWindowFocused ?? this.isWindowFocused,
      wrongWords: wrongWords ?? this.wrongWords,
      omittedWords: omittedWords ?? this.omittedWords,
      grossWpm: grossWpm ?? this.grossWpm,
      netWpm: netWpm ?? this.netWpm,
      accuracy: accuracy ?? this.accuracy,
      totalWordsTyped: totalWordsTyped ?? this.totalWordsTyped,
      correctWords: correctWords ?? this.correctWords,

      finalMarks: finalMarks ?? this.finalMarks,

      isPassed: isPassed ?? this.isPassed,

      correctKeystrokes: correctKeystrokes ?? this.correctKeystrokes,

      incorrectKeystrokes: incorrectKeystrokes ?? this.incorrectKeystrokes,
      disableBackspace: disableBackspace ?? this.disableBackspace,
      hidePassage: hidePassage ?? this.hidePassage,
    );
  }
}

class TypingSessionNotifier extends Notifier<TypingSessionState> {
  Timer? _countdownTimer;

  @override
  TypingSessionState build() {
    ref.onDispose(() {
      _countdownTimer?.cancel();
    });

    Future.microtask(() {
      loadPassagesFromAsset();
    });

    return TypingSessionState();
  }

  void evaluateTyping() {
    final source =
        state.selectedPassage?.content.trim().split(RegExp(r'\s+')) ?? [];

    final typed = state.input.trim().split(RegExp(r'\s+'));

    int wrong = 0;
    int omitted = 0;
    int correct = 0;

    int correctKeys = 0;
    int incorrectKeys = 0;

    int sourceIndex = 0;
    int typedIndex = 0;

    // DYNAMIC REALIGNMENT
    while (sourceIndex < source.length && typedIndex < typed.length) {
      if (typed[typedIndex] == source[sourceIndex]) {
        correct++;

        correctKeys += typed[typedIndex].length;

        sourceIndex++;
        typedIndex++;
      } else {
        // LOOK AHEAD
        bool realigned = false;

        for (int i = 1; i <= 3; i++) {
          if (sourceIndex + i < source.length &&
              typed[typedIndex] == source[sourceIndex + i]) {
            omitted += i;
            sourceIndex += i;
            realigned = true;
            break;
          }
        }

        if (!realigned) {
          wrong++;

          incorrectKeys += typed[typedIndex].length;

          sourceIndex++;
          typedIndex++;
        }
      }
    }

    // Remaining omitted words
    omitted += source.length - sourceIndex;

    final totalWrong = wrong + omitted;

    final minutes = (600 - state.timeRemaining) / 60;

    final double grossWpm = minutes > 0 ? typed.length / minutes : 0.0;

    final double netWpm = minutes > 0
        ? (typed.length - totalWrong) / minutes
        : 0.0;

    final double accuracy = typed.isEmpty
        ? 100
        : ((typed.length - totalWrong) / typed.length) * 100;

    final double deductedMarks = totalWrong * 0.25;

    double finalMarks = 20 - deductedMarks;

    if (finalMarks < 0) {
      finalMarks = 0;
    }

    final bool passed = finalMarks >= 10;

    state = state.copyWith(
      wrongWords: wrong,
      omittedWords: omitted,

      grossWpm: grossWpm < 0 ? 0 : grossWpm,

      netWpm: netWpm < 0 ? 0 : netWpm,

      accuracy: accuracy,

      totalWordsTyped: typed.length,

      correctWords: correct,

      finalMarks: finalMarks,

      isPassed: passed,

      correctKeystrokes: correctKeys,

      incorrectKeystrokes: incorrectKeys,
    );
  }

  Future<void> loadPassagesFromAsset() async {
    try {
      final rawData = await rootBundle.loadString('assets/passages.txt');
      final regex = RegExp(r'Passage\s*[-–—]\s*(\d+)');
      final matches = regex.allMatches(rawData).toList();

      debugPrint("TOTAL MATCHES: ${matches.length}");

      List<Passage> loaded = [];

      for (int i = 0; i < matches.length; i++) {
        final start = matches[i].end;

        final end = i + 1 < matches.length
            ? matches[i + 1].start
            : rawData.length;

        String content = rawData
            .substring(start, end)
            .replaceAll(RegExp(r'\(\d+\s*Words\)', caseSensitive: false), '')
            .replaceAll(RegExp(r'[―‖]'), '"')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        if (content.isEmpty) continue;

        loaded.add(
          Passage(
            id: matches[i].group(1)!,
            title: "Passage - ${matches[i].group(1)!}",
            content: content,
          ),
        );
      }

      debugPrint("FINAL LOADED: ${loaded.length}");

      state = state.copyWith(
        availablePassages: loaded,
        selectedPassage: loaded.isNotEmpty ? loaded.first : null,
      );
    } catch (e) {
      debugPrint("PASSAGE LOAD ERROR: $e");
    }
  }

  void _insertFallback() {
    final fallback = Passage(
      id: "1",
      title: "Passage - 1 (Fallback)",
      content:
          "On 24 April 2026, the political developments involving Raghav Chadha and Aam Aadmi Party brought the anti-defection law back into sharp focus. Interestingly, the date carries a distinct constitutional significance. On 24 April 1973, the Supreme Court delivered its landmark judgment in Kesavananda Bharati v. State of Kerala, laying down the basic structure doctrine - a doctrine that safeguards the core features of the Constitution, including democracy itself.",
    );
    state = state.copyWith(
      availablePassages: [fallback],
      selectedPassage: fallback,
    );
  }

  void selectPassage(Passage passage) {
    resetSession();
    state = state.copyWith(selectedPassage: passage);
  }

  void updateFocus(bool hasFocus) {
    state = state.copyWith(isWindowFocused: hasFocus);
  }

  void togglePassage(bool value) {
    state = state.copyWith(hidePassage: value);
  }

  void toggleBackspace(bool value) {
    state = state.copyWith(disableBackspace: value);
  }

  void startTimerLoop() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.status == SessionStatus.active) {
        if (state.timeRemaining <= 1) {
          completeSession();
        } else {
          state = state.copyWith(timeRemaining: state.timeRemaining - 1);

          evaluateTyping();
        }
      } else {
        timer.cancel();
      }
    });
  }

  void processInput(String newValue, bool wasBackspaceAttempt) {
    if (state.status == SessionStatus.finished) return;

    if (wasBackspaceAttempt) {
      state = state.copyWith(backspaceCount: state.backspaceCount + 1);
      return;
    }

    // Auto-start the timer on the first key pressed
    if (state.status == SessionStatus.idle && newValue.isNotEmpty) {
      state = state.copyWith(status: SessionStatus.active);
      startTimerLoop();
      evaluateTyping();
    }

    int newKeystrokes = state.grossKeystrokes;
    if (newValue.length > state.input.length) {
      newKeystrokes += (newValue.length - state.input.length);
    }

    state = state.copyWith(input: newValue, grossKeystrokes: newKeystrokes);

    evaluateTyping();
  }

  void completeSession() {
    _countdownTimer?.cancel();
    state = state.copyWith(status: SessionStatus.finished);
  }

  void resetSession() {
    _countdownTimer?.cancel();
    state = state.copyWith(
      input: "",
      grossKeystrokes: 0,
      backspaceCount: 0,
      timeRemaining: 600,
      status: SessionStatus.idle,
      wrongWords: 0,
      omittedWords: 0,
      grossWpm: 0,
      netWpm: 0,
      accuracy: 100,
      totalWordsTyped: 0,
    );
  }
}

final typingSessionProvider =
    NotifierProvider<TypingSessionNotifier, TypingSessionState>(() {
      return TypingSessionNotifier();
    });

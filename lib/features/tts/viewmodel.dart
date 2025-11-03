import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum TtsState { playing, stopped, paused, continued }

class TtsViewModel extends ChangeNotifier {
  late final FlutterTts _flutterTts;

  String? language;
  String? engine;
  double volume = 0.5;
  double pitch = 1.0;
  double rate = 0.5;
  bool isCurrentLanguageInstalled = false;

  String? _newVoiceText;
  int? inputLength;

  TtsState ttsState = TtsState.stopped;

  bool get isPlaying => ttsState == TtsState.playing;
  bool get isStopped => ttsState == TtsState.stopped;
  bool get isPaused => ttsState == TtsState.paused;
  bool get isContinued => ttsState == TtsState.continued;

  bool get isIOS => !kIsWeb && Platform.isIOS;
  bool get isAndroid => !kIsWeb && Platform.isAndroid;
  bool get isWindows => !kIsWeb && Platform.isWindows;
  bool get isWeb => kIsWeb;

  String get text => _newVoiceText ?? '';

  Future<void> init() async {
    _flutterTts = FlutterTts();

    await _setAwaitOptions();

    if (isAndroid) {
      _getDefaultEngine();
      _getDefaultVoice();
    }

    _flutterTts.setStartHandler(() {
      ttsState = TtsState.playing;
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      ttsState = TtsState.stopped;
      notifyListeners();
    });

    _flutterTts.setCancelHandler(() {
      ttsState = TtsState.stopped;
      notifyListeners();
    });

    _flutterTts.setPauseHandler(() {
      ttsState = TtsState.paused;
      notifyListeners();
    });

    _flutterTts.setContinueHandler(() {
      ttsState = TtsState.continued;
      notifyListeners();
    });

    _flutterTts.setErrorHandler((msg) {
      ttsState = TtsState.stopped;
      notifyListeners();
    });
  }

  Future<dynamic> getLanguages() => _flutterTts.getLanguages;
  Future<dynamic> getEngines() => _flutterTts.getEngines;

  Future<void> _getDefaultEngine() async {
    try {
      var e = await _flutterTts.getDefaultEngine;
      if (e != null) engine = e as String?;
    } catch (_) {}
  }

  Future<void> _getDefaultVoice() async {
    try {
      var v = await _flutterTts.getDefaultVoice;
      if (v != null) {
        // default voice returned as a map or string depending on platform
      }
    } catch (_) {}
  }

  Future<void> speak() async {
    await _flutterTts.setVolume(volume);
    await _flutterTts.setSpeechRate(rate);
    await _flutterTts.setPitch(pitch);

    if (_newVoiceText != null && _newVoiceText!.isNotEmpty) {
      await _flutterTts.speak(_newVoiceText!);
    }
  }

  Future<void> _setAwaitOptions() async {
    await _flutterTts.awaitSpeakCompletion(true);
  }

  Future<void> stop() async {
    var result = await _flutterTts.stop();
    if (result == 1) {
      ttsState = TtsState.stopped;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    try {
      var result = await _flutterTts.pause();
      if (result == 1) {
        ttsState = TtsState.paused;
        notifyListeners();
      }
    } catch (_) {
      // Some platforms may not support pause
    }
  }

  Future<int?> getMaxSpeechInputLength() async {
    try {
      inputLength = await _flutterTts.getMaxSpeechInputLength;
      notifyListeners();
      return inputLength;
    } catch (_) {
      return null;
    }
  }

  void setEngine(String selectedEngine) async {
    await _flutterTts.setEngine(selectedEngine);
    engine = selectedEngine;
    language = null;
    notifyListeners();
  }

  void setLanguage(String selectedLanguage) async {
    language = selectedLanguage;
    await _flutterTts.setLanguage(selectedLanguage);
    if (isAndroid) {
      _flutterTts.isLanguageInstalled(selectedLanguage).then((value) {
        isCurrentLanguageInstalled = value as bool;
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  void updateText(String text) {
    _newVoiceText = text;
    notifyListeners();
  }

  void setVolume(double v) {
    volume = v;
    notifyListeners();
  }

  void setPitch(double p) {
    pitch = p;
    notifyListeners();
  }

  void setRate(double r) {
    rate = r;
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      _flutterTts.stop();
    } catch (_) {}
    super.dispose();
  }
}

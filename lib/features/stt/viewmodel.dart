import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// ViewModel for the STT feature. Keeps the UI (page) free of logic
/// and provides observable state via ChangeNotifier.
class SttViewModel extends ChangeNotifier {
	final SpeechToText _stt = SpeechToText();

	String lastWords = '';
	String status = '';
	bool enabled = false;

	bool get isListening => _stt.isListening;
	bool get isNotListening => _stt.isNotListening;

	/// Initialize the underlying speech service. Updates `enabled` and `status`.
	/// Initialize the underlying speech plugin and update state.
	Future<bool> init() async {
		try {
			final ok = await _stt.initialize(
				onStatus: (s) {
					status = 'Status: $s';
					notifyListeners();
				},
				onError: (e) {
					status = 'Error: $e';
					notifyListeners();
				},
			);
			enabled = ok;
			if (status.isEmpty) status = enabled ? 'Speech recognition available' : 'Speech recognition not available (initialize returned false)';
			notifyListeners();
			return ok;
		} catch (e) {
			enabled = false;
			status = 'Initialization error: $e';
			notifyListeners();
			return false;
		}
	}

	/// Start listening and update `lastWords` when results arrive.
	Future<void> start() async {
		if (!enabled) {
			await init();
			if (!enabled) return;
		}

		try {
			await _stt.listen(onResult: (SpeechRecognitionResult result) {
				lastWords = result.recognizedWords;
				notifyListeners();
			});
		} catch (e) {
			status = 'Could not start listening: $e';
			notifyListeners();
		}
	}

	Future<void> stop() async {
		await _stt.stop();
		notifyListeners();
	}

	@override
	void dispose() {
		// Ensure listening is stopped when the VM is disposed.
		try {
			_stt.stop();
		} catch (_) {}
		super.dispose();
	}
}

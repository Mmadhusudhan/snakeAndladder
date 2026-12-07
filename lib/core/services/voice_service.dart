import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads cheers and key game moments aloud. Picks a female voice when the
/// platform offers one. Never throws into the UI.
abstract class VoiceService {
  bool get enabled;
  set enabled(bool value);
  Future<void> speak(String text);
  Future<void> stop();
  void dispose();
}

class TtsVoiceService implements VoiceService {
  TtsVoiceService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _enabled = true;
  bool _ready = false;
  bool _broken = false;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) stop();
  }

  Future<void> _init() async {
    if (_ready || _broken) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);
      await _pickFemaleVoice();
      _ready = true;
    } catch (e) {
      debugPrint('TTS init failed: $e');
      _broken = true;
    }
  }

  /// Prefer a voice that reports itself as female, else a known female
  /// voice name, else leave the platform default.
  Future<void> _pickFemaleVoice() async {
    final raw = await _tts.getVoices;
    if (raw is! List) return;
    final voices = raw.whereType<Map>().map((m) => m.map((k, v) => MapEntry('$k', '$v'))).toList();
    Map<String, String>? pick;
    bool english(Map<String, String> v) => (v['locale'] ?? v['language'] ?? '').toLowerCase().startsWith('en');
    for (final v in voices) {
      if (english(v) && (v['gender'] ?? '').toLowerCase() == 'female') {
        pick = v;
        break;
      }
    }
    const femaleNames = ['samantha', 'karen', 'moira', 'tessa', 'fiona', 'zira', 'female', 'en-us-x-sfg', 'en-gb-x-gba', 'en-in-x-ena'];
    pick ??= voices.cast<Map<String, String>?>().firstWhere(
          (v) => v != null && english(v) && femaleNames.any((n) => (v['name'] ?? '').toLowerCase().contains(n)),
          orElse: () => null,
        );
    if (pick != null) {
      await _tts.setVoice({'name': pick['name'] ?? '', 'locale': pick['locale'] ?? pick['language'] ?? 'en-US'});
    }
  }

  @override
  Future<void> speak(String text) async {
    if (!_enabled || text.trim().isEmpty) return;
    await _init();
    if (_broken) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    stop();
  }
}

/// Records what would have been spoken (tests, headless).
class SilentVoiceService implements VoiceService {
  final List<String> spoken = [];

  @override
  bool enabled = true;

  @override
  Future<void> speak(String text) async {
    if (enabled && text.trim().isNotEmpty) spoken.add(text);
  }

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

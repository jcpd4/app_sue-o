import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  TtsService() {
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("es-ES");
    await _flutterTts.setSpeechRate(0.45); // Velocidad natural y pausada
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0); // Tono neutro
  }

  Future<void> speak(String text, {Function? onComplete}) async {
    _flutterTts.setCompletionHandler(() {
      if (onComplete != null) onComplete();
    });
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}

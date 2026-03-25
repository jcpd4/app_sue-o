import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

class GeminiService {
  // ATENCIÓN: Solo para pruebas locales de desarrollo. En producción, 
  // la llamada a la IA debería ejecutarse en un entorno seguro (ej. Cloud Functions)
  static const String _apiKey = 'PON_TU_API_KEY_AQUI'; 

  Future<String> analyzeDream(String dreamText) async {
    if (_apiKey == 'PON_TU_API_KEY_AQUI' || _apiKey.isEmpty) {
      await Future.delayed(const Duration(seconds: 3));
      return "El oráculo percibe un sueño fascinante... Muestra un fuerte deseo subconsciente por alcanzar metas nuevas y explorar territorios desconocidos. Hoy es un excelente día para dar el primer paso hacia ese gran proyecto que tienes en mente. ¡Confía en tu intuición y brilla!";
    }

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      final prompt = '''Eres un psicólogo experto y un oráculo místico amable. Analiza el siguiente sueño en un único párrafo corto (máximo 3 frases) y ofréceme un mensaje motivador y positivo para afrontar mi día. 
      SUEÑO: "$dreamText"''';
      
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? 'Las estrellas están nubladas. No he podido interpretar este sueño a fondo.';
    } catch (e) {
      return 'Error al conectar con la IA de Gemini: $e';
    }
  }

  // Nuevo método Chat contextual en base a un sueño
  ChatSession? startDreamChat() {
    if (_apiKey == 'PON_TU_API_KEY_AQUI' || _apiKey.isEmpty) return null;
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash', 
        apiKey: _apiKey,
        systemInstruction: Content.system("Eres un experto terapeuta de sueños y un oráculo amable. El usuario te hablará sobre su sueño. Hazle preguntas cortas, empáticas y muy cálidas para indagar más sobre sus emociones o colores del sueño. Responde de forma muy breve (máximo 1-2 frases)."),
      );
      return model.startChat();
    } catch (e) {
      return null;
    }
  }
}

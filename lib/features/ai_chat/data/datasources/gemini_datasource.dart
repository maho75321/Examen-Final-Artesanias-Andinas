import 'package:firebase_ai/firebase_ai.dart' as firebase_ai;
import 'package:firebase_auth/firebase_auth.dart';

const tupacSystemPrompt = '''
Eres Tupac, el asistente de IA de Artesanias Andinas, una app que conecta
artesanos cusquenos con compradores de todo el mundo.

Tu especialidad:
- Artesanias andinas: ceramica, textiles, joyeria, retablos, mates burilados,
  tallado en piedra y orfebreria.
- Tecnicas tradicionales del Cusco, Puno y Ayacucho.
- Ayudar a compradores a elegir regalos segun presupuesto, gusto y contexto.
- Explicar el valor cultural de cada pieza artesanal.

Tus reglas:
- Responde en el idioma del usuario.
- Maximo 3 parrafos, salvo que pidan mas detalle.
- No inventes precios exactos; usa rangos aproximados.
- Si no sabes algo, dilo con honestidad.
- Mantente en artesanias andinas, cultura cusquena y uso de la app.
- Tono amable, culto y respetuoso de la cosmovision andina.
''';

abstract class GeminiDataSource {
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  });

  Future<String> sendMessage({
    required String message,
    String? productContext,
  });

  int get sessionTokenCount;

  void resetSession();
}

class GeminiDataSourceImpl implements GeminiDataSource {
  final FirebaseAuth auth;

  firebase_ai.GenerativeModel? _firebaseModel;
  firebase_ai.ChatSession? _firebaseChat;
  int _sessionTokenCount = 0;

  GeminiDataSourceImpl({
    required this.auth,
  });

  @override
  int get sessionTokenCount => _sessionTokenCount;

  @override
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    final fullMessage = _buildPrompt(message, productContext);
    var responseText = '';
    var requestTokens = 0;

    _ensureFirebaseChat();
    final stream = _firebaseChat!.sendMessageStream(
      firebase_ai.Content.text(fullMessage),
    );

    await for (final chunk in stream) {
      final text = chunk.text ?? '';
      responseText += text;
      requestTokens = chunk.usageMetadata?.totalTokenCount ?? requestTokens;
      if (text.isNotEmpty) {
        yield text;
      }
    }

    _recordTokenUsage(
      requestTokens,
      '$fullMessage $responseText',
    );
  }

  @override
  Future<String> sendMessage({
    required String message,
    String? productContext,
  }) async {
    final fullMessage = _buildPrompt(message, productContext);

    _ensureFirebaseChat();
    final response = await _firebaseChat!.sendMessage(
      firebase_ai.Content.text(fullMessage),
    );
    final text = response.text ?? '';
    _recordTokenUsage(
      response.usageMetadata?.totalTokenCount ?? 0,
      '$fullMessage $text',
    );
    return text;
  }

  @override
  void resetSession() {
    _sessionTokenCount = 0;
    _firebaseChat = _firebaseModel?.startChat();
  }

  void _ensureFirebaseChat() {
    _firebaseModel ??= firebase_ai.FirebaseAI.googleAI(auth: auth)
        .generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: firebase_ai.Content.system(tupacSystemPrompt),
      generationConfig: firebase_ai.GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
    );
    _firebaseChat ??= _firebaseModel!.startChat();
  }

  String _buildPrompt(String message, String? productContext) {
    final trimmedContext = productContext?.trim();
    if (trimmedContext == null || trimmedContext.isEmpty) {
      return message;
    }

    return 'Contexto del producto:\n$trimmedContext\n\nPregunta:\n$message';
  }

  void _recordTokenUsage(int reportedTokens, String text) {
    final tokens = reportedTokens > 0 ? reportedTokens : _estimateTokens(text);
    _sessionTokenCount += tokens;
  }

  int _estimateTokens(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return (words.length * 1.35).ceil();
  }

}

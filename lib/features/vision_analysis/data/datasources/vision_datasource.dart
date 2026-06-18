import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart' as firebase_ai;
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/craft_analysis_entity.dart';

const _promptRapido = '''
Analiza esta imagen de una artesania andina en exactamente 3 lineas:
1. TIPO: Que tipo de artesania es? (ceramica, textil, joyeria, tallado...)
2. TECNICA: Que tecnica artesanal se uso?
3. ORIGEN: De que region andina podria ser? (Cusco, Puno, Ayacucho...)
Se conciso y preciso. Si no puedes identificar algo, dilo honestamente.
''';

const _promptDetallado = '''
Eres un experto en artesanias andinas del Peru. Analiza esta imagen en detalle:

## Identificacion
- Tipo de artesania:
- Tecnica principal:
- Materiales probables:

## Origen Cultural
- Region andina probable:
- Pueblo o comunidad artesanal:
- Periodo o influencia cultural:

## Valor y Mercado
- Rango de precio estimado (exportacion, en USD):
- Demanda internacional:
- Cuidados y conservacion:

## Valor Cultural
- Significado simbolico o historia de esta artesania:

Responde en espanol. Si no ves claramente la artesania, pide mejor iluminacion.
''';

const _promptCotizacion = '''
Eres un experto tasador de artesanias andinas. Analiza esta imagen y proporciona:

## Tipo de Artesania
- Clasificacion: textil, ceramica, joyeria, tallado, orfebreria u otro.

## Tecnica Utilizada
- Tecnica artesanal probable y evidencia visual.

## Origen Regional
- Region andina probable: Cusco, Puno, Ayacucho u otra.

## Materiales
- Materiales principales y secundarios probables.

## Cotizacion
- Precio estimado USD: indica un valor o rango bajo-alto.
- Precio estimado PEN: indica un valor o rango bajo-alto.
- Factores que afectan el precio: calidad, rareza, acabado y valor cultural.

## Consejos para el Comprador
- Conservacion, autenticidad y valor cultural.

Responde en espanol con formato Markdown. Si no puedes identificar algo, dilo honestamente.
''';

abstract class VisionDataSource {
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  });

  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  });
}

class VisionDataSourceImpl implements VisionDataSource {
  final FirebaseAuth auth;
  firebase_ai.GenerativeModel? _model;

  VisionDataSourceImpl({
    required this.auth,
  });

  @override
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) async* {
    _validateImageBytes(imageBytes);

    var prompt = switch (mode) {
      AnalysisMode.quick => _promptRapido,
      AnalysisMode.cotizacion => _promptCotizacion,
      AnalysisMode.detailed || AnalysisMode.custom => _promptDetallado,
    };
    final context = productContext?.trim();
    if (context != null && context.isNotEmpty) {
      prompt = 'Contexto del producto: $context\n\n$prompt';
    }

    yield* _sendVisionPrompt(prompt: prompt, imageBytes: imageBytes);
  }

  @override
  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) async* {
    _validateImageBytes(imageBytes);

    final prompt = '''
Responde esta pregunta sobre la artesania de la imagen:

$question

Basa tu respuesta solo en lo que ves en la imagen. Si no puedes responder con certeza, dilo.
''';

    yield* _sendVisionPrompt(prompt: prompt, imageBytes: imageBytes);
  }

  Stream<String> _sendVisionPrompt({
    required String prompt,
    required Uint8List imageBytes,
  }) async* {
    _ensureModel();

    final responseStream = _model!.generateContentStream([
      firebase_ai.Content.multi([
        firebase_ai.TextPart(prompt),
        firebase_ai.InlineDataPart('image/jpeg', imageBytes),
      ]),
    ]);

    await for (final chunk in responseStream) {
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }

  void _ensureModel() {
    _model ??= firebase_ai.FirebaseAI.googleAI(auth: auth).generativeModel(
      model: 'gemini-2.5-flash',
      generationConfig: firebase_ai.GenerationConfig(
        temperature: 0.4,
        topK: 32,
        topP: 0.90,
        maxOutputTokens: 1024,
      ),
    );
  }

  void _validateImageBytes(Uint8List imageBytes) {
    if (imageBytes.isEmpty) {
      throw const FormatException('La imagen esta vacia o no se pudo leer.');
    }
  }
}

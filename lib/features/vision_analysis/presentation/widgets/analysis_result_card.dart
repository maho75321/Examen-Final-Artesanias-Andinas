import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../domain/entities/craft_analysis_entity.dart';

class AnalysisResultCard extends StatelessWidget {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;

  const AnalysisResultCard({
    super.key,
    this.analysis,
    required this.isAnalyzing,
  });

  @override
  Widget build(BuildContext context) {
    if (analysis == null && !isAnalyzing) {
      return const Center(
        child: Text(
          'Toca un boton para analizar la artesania',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    if (isAnalyzing && (analysis?.analysisText.isEmpty ?? true)) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Gemini esta analizando la artesania...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final current = analysis;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (current != null)
          Chip(
            label: Text(
              _modeLabel(current.mode),
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.teal.shade50,
          ),
        const SizedBox(height: 8),
        MarkdownBody(
          data: current?.analysisText ?? '',
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(fontSize: 15, height: 1.5),
            h2: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
            listBullet: const TextStyle(fontSize: 15),
          ),
        ),
        if (current?.isStreaming == true)
          const Text(
            '|',
            style: TextStyle(
              color: Colors.teal,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
      ],
    );
  }

  String _modeLabel(AnalysisMode mode) {
    return switch (mode) {
      AnalysisMode.quick => 'Analisis rapido',
      AnalysisMode.detailed => 'Analisis detallado',
      AnalysisMode.custom => 'Pregunta libre',
      AnalysisMode.cotizacion => 'Cotizacion inteligente',
    };
  }
}

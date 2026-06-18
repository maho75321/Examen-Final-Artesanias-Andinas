import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../domain/repositories/image_analysis_repository.dart';
import '../../domain/usecases/analyze_image_usecase.dart';
import '../../domain/usecases/ask_about_image_usecase.dart';

class VisionState {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;
  final String? error;

  const VisionState({
    this.analysis,
    this.isAnalyzing = false,
    this.error,
  });

  VisionState copyWith({
    CraftAnalysisEntity? analysis,
    bool? isAnalyzing,
    String? error,
  }) {
    return VisionState(
      analysis: analysis ?? this.analysis,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      error: error,
    );
  }
}

class VisionNotifier extends StateNotifier<VisionState> {
  final AnalyzeImageUseCase analyze;
  final AskAboutImageUseCase ask;
  final ImageAnalysisRepository repository;

  VisionNotifier({
    required this.analyze,
    required this.ask,
    required this.repository,
  }) : super(const VisionState());

  Future<Uint8List> _readImageBytes(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) {
      throw const FileSystemException('No se encontro la imagen');
    }
    return file.readAsBytes();
  }

  Future<void> analyzeImage({
    required String imagePath,
    required AnalysisMode mode,
    String? productContext,
    String? userId,
  }) async {
    await _runAnalysis(
      imagePath: imagePath,
      mode: mode,
      productContext: productContext,
      userId: userId,
    );
  }

  Future<void> askAboutImage({
    required String imagePath,
    required String question,
    String? userId,
  }) async {
    if (question.trim().isEmpty) return;

    await _runAnalysis(
      imagePath: imagePath,
      mode: AnalysisMode.custom,
      question: question.trim(),
      userId: userId,
    );
  }

  Future<void> _runAnalysis({
    required String imagePath,
    required AnalysisMode mode,
    String? question,
    String? productContext,
    String? userId,
  }) async {
    state = state.copyWith(isAnalyzing: true, error: null);

    try {
      final bytes = await _readImageBytes(imagePath);
      var analysis = CraftAnalysisEntity(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        imagePath: imagePath,
        analysisText: '',
        mode: mode,
        analyzedAt: DateTime.now(),
        isStreaming: true,
        customQuestion: question,
        productId: productContext,
      );

      state = state.copyWith(analysis: analysis);
      var accumulated = '';
      var failed = false;

      final stream = mode == AnalysisMode.custom
          ? ask(
              AskAboutImageParams(
                imageBytes: bytes,
                question: question ?? '',
              ),
            )
          : analyze(
              AnalyzeImageParams(
                imageBytes: bytes,
                mode: mode,
                productContext: productContext,
              ),
            );

      await for (final chunk in stream) {
        chunk.fold(
          (failure) {
            failed = true;
            analysis = analysis.copyWith(
              analysisText: 'Error: ${failure.message}',
              isStreaming: false,
            );
            state = state.copyWith(
              analysis: analysis,
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;
            analysis = analysis.copyWith(analysisText: accumulated);
            state = state.copyWith(analysis: analysis);
          },
        );
      }

      if (failed) return;

      analysis = analysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      );
      state = state.copyWith(
        analysis: analysis,
        isAnalyzing: false,
      );

      if (userId != null && userId.isNotEmpty && analysis.isComplete) {
        unawaited(
          repository.saveAnalysis(userId: userId, analysis: analysis),
        );
      }
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  void reset() => state = const VisionState();
}

final visionProvider =
    StateNotifierProvider.autoDispose<VisionNotifier, VisionState>((ref) {
  return VisionNotifier(
    analyze: sl<AnalyzeImageUseCase>(),
    ask: sl<AskAboutImageUseCase>(),
    repository: sl<ImageAnalysisRepository>(),
  );
});

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../ai_chat/domain/usecases/send_message_usecase.dart';
import '../../../auth/domain/usecases/authenticate_biometric_usecase.dart';
import '../../../camera/domain/usecases/pick_from_gallery_usecase.dart';
import '../../../camera/domain/usecases/take_photo_usecase.dart';
import '../../../location/domain/entities/location_entity.dart';
import '../../../location/domain/usecases/get_current_location_usecase.dart';
import '../../../vision_analysis/domain/entities/craft_analysis_entity.dart';
import '../../../vision_analysis/domain/usecases/analyze_image_usecase.dart';
import '../../domain/entities/cotizacion_entity.dart';
import '../../domain/repositories/cotizacion_repository.dart';

enum CotizacionAction { camera, gallery }

class CotizacionChatMessage {
  final String text;
  final bool fromUser;
  final bool isStreaming;

  const CotizacionChatMessage({
    required this.text,
    required this.fromUser,
    this.isStreaming = false,
  });

  CotizacionChatMessage copyWith({
    String? text,
    bool? isStreaming,
  }) {
    return CotizacionChatMessage(
      text: text ?? this.text,
      fromUser: fromUser,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}

class CotizacionState {
  final bool isLoading;
  final bool isAnalyzing;
  final bool isSaving;
  final bool isAuthenticated;
  final String? error;
  final String? imagePath;
  final String? analysisResult;
  final LocationEntity? ubicacion;
  final CotizacionEntity? cotizacion;
  final List<CotizacionEntity> historial;
  final List<CotizacionChatMessage> chatMessages;

  const CotizacionState({
    this.isLoading = false,
    this.isAnalyzing = false,
    this.isSaving = false,
    this.isAuthenticated = false,
    this.error,
    this.imagePath,
    this.analysisResult,
    this.ubicacion,
    this.cotizacion,
    this.historial = const [],
    this.chatMessages = const [],
  });

  CotizacionState copyWith({
    bool? isLoading,
    bool? isAnalyzing,
    bool? isSaving,
    bool? isAuthenticated,
    String? error,
    String? imagePath,
    String? analysisResult,
    LocationEntity? ubicacion,
    CotizacionEntity? cotizacion,
    List<CotizacionEntity>? historial,
    List<CotizacionChatMessage>? chatMessages,
    bool clearError = false,
  }) {
    return CotizacionState(
      isLoading: isLoading ?? this.isLoading,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isSaving: isSaving ?? this.isSaving,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: clearError ? null : error,
      imagePath: imagePath ?? this.imagePath,
      analysisResult: analysisResult ?? this.analysisResult,
      ubicacion: ubicacion ?? this.ubicacion,
      cotizacion: cotizacion ?? this.cotizacion,
      historial: historial ?? this.historial,
      chatMessages: chatMessages ?? this.chatMessages,
    );
  }
}

class CotizacionNotifier extends StateNotifier<CotizacionState> {
  final AuthenticateBiometricUseCase _authenticate;
  final AnalyzeImageUseCase _analyzeImage;
  final GetCurrentLocationUseCase _getLocation;
  final SendMessageStreamingUseCase _sendMessage;
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickGallery;
  final CotizacionRepository _repository;
  final Uuid _uuid;

  CotizacionNotifier({
    required AuthenticateBiometricUseCase authenticate,
    required AnalyzeImageUseCase analyzeImage,
    required GetCurrentLocationUseCase getLocation,
    required SendMessageStreamingUseCase sendMessage,
    required TakePhotoUseCase takePhoto,
    required PickFromGalleryUseCase pickGallery,
    required CotizacionRepository repository,
    Uuid uuid = const Uuid(),
  })  : _authenticate = authenticate,
        _analyzeImage = analyzeImage,
        _getLocation = getLocation,
        _sendMessage = sendMessage,
        _takePhoto = takePhoto,
        _pickGallery = pickGallery,
        _repository = repository,
        _uuid = uuid,
        super(const CotizacionState());

  Future<bool> verificarBiometria() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _authenticate(
      const AuthenticateBiometricParams(
        reason: 'Verifica tu identidad para cotizar artesanias',
      ),
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          error: failure.message,
        );
        return false;
      },
      (success) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: success,
          error: success ? null : 'Autenticacion biometrica fallida',
        );
        return success;
      },
    );
  }

  Future<void> iniciarCotizacion(CotizacionAction action) async {
    if (!await _ensureAuthenticated(force: true)) return;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = action == CotizacionAction.camera
        ? await _takePhoto(NoParams())
        : await _pickGallery(NoParams());

    await result.fold(
      (failure) async {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (photo) async {
        state = state.copyWith(
          isLoading: false,
          imagePath: photo.localPath,
          analysisResult: '',
        );
        await analizarFoto(photo.localPath);
      },
    );
  }

  Future<void> analizarFoto(String imagePath) async {
    if (!await _ensureAuthenticated()) return;

    state = state.copyWith(
      isAnalyzing: true,
      imagePath: imagePath,
      analysisResult: '',
      clearError: true,
    );

    try {
      final file = File(imagePath);
      if (!file.existsSync()) {
        state = state.copyWith(
          isAnalyzing: false,
          error: 'No se encontro la imagen seleccionada',
        );
        return;
      }

      final bytes = await file.readAsBytes();
      var accumulated = '';
      var failed = false;

      await for (final chunk in _analyzeImage(
        AnalyzeImageParams(
          imageBytes: bytes,
          mode: AnalysisMode.cotizacion,
        ),
      )) {
        chunk.fold(
          (failure) {
            failed = true;
            state = state.copyWith(
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;
            state = state.copyWith(analysisResult: accumulated);
          },
        );
      }

      if (failed) return;

      final ubicacion = await _capturarUbicacionInterna();
      final cotizacion = _buildCotizacion(
        imagePath: imagePath,
        analysisText: accumulated,
        ubicacion: ubicacion,
      );

      state = state.copyWith(
        isAnalyzing: false,
        analysisResult: accumulated,
        ubicacion: ubicacion,
        cotizacion: cotizacion,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> capturarUbicacion() async {
    final ubicacion = await _capturarUbicacionInterna();
    state = state.copyWith(ubicacion: ubicacion);
  }

  Future<void> guardarCotizacion(String? userId) async {
    if (!await _ensureAuthenticated(force: true)) return;

    final base = state.cotizacion;
    if (base == null) {
      state = state.copyWith(error: 'Primero analiza una artesania');
      return;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    final result = await _repository.createCotizacion(
      base.copyWith(userId: userId),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isSaving: false,
        error: failure.message,
      ),
      (saved) => state = state.copyWith(
        isSaving: false,
        cotizacion: saved,
        historial: [saved, ...state.historial.where((e) => e.id != saved.id)],
      ),
    );
  }

  Future<void> cargarHistorial(String? userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.getHistorial(userId: userId);
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (historial) => state = state.copyWith(
        isLoading: false,
        historial: historial,
      ),
    );
  }

  Future<void> preguntarATupac(String pregunta) async {
    final trimmed = pregunta.trim();
    if (trimmed.isEmpty || state.isLoading) return;
    if (!await _ensureAuthenticated(force: true)) return;

    final context = _contextoCotizacion();
    final userMessage = CotizacionChatMessage(text: trimmed, fromUser: true);
    const assistantSeed = CotizacionChatMessage(
      text: '',
      fromUser: false,
      isStreaming: true,
    );

    state = state.copyWith(
      isLoading: true,
      chatMessages: [...state.chatMessages, userMessage, assistantSeed],
      clearError: true,
    );

    var accumulated = '';
    var failed = false;

    await for (final chunk in _sendMessage(
      SendMessageParams(
        message: trimmed,
        productContext: context,
      ),
    )) {
      chunk.fold(
        (failure) {
          failed = true;
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
            chatMessages: _replaceLastAssistant(
              'Error: ${failure.message}',
              isStreaming: false,
            ),
          );
        },
        (token) {
          accumulated += token;
          state = state.copyWith(
            chatMessages: _replaceLastAssistant(accumulated),
          );
        },
      );
    }

    if (failed) return;

    state = state.copyWith(
      isLoading: false,
      chatMessages: _replaceLastAssistant(
        accumulated,
        isStreaming: false,
      ),
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<bool> _ensureAuthenticated({bool force = false}) async {
    if (!force && state.isAuthenticated) return true;
    return verificarBiometria();
  }

  Future<LocationEntity?> _capturarUbicacionInterna() async {
    final result = await _getLocation(NoParams());
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (ubicacion) => ubicacion,
    );
  }

  CotizacionEntity _buildCotizacion({
    required String imagePath,
    required String analysisText,
    LocationEntity? ubicacion,
  }) {
    final parsed = CotizacionParser.parse(analysisText);
    return CotizacionEntity(
      id: _uuid.v4(),
      imagePath: imagePath,
      imageUrl: '',
      analysisText: analysisText,
      tipo: parsed.tipo,
      tecnica: parsed.tecnica,
      origen: parsed.origen,
      material: parsed.material,
      precioEstimadoUsd: parsed.precioUsd,
      precioEstimadoSoles: parsed.precioSoles,
      ubicacion: ubicacion,
      createdAt: DateTime.now(),
    );
  }

  String _contextoCotizacion() {
    final cotizacion = state.cotizacion;
    final analysis = state.analysisResult ?? cotizacion?.analysisText ?? '';
    return '''
Contexto de cotizacion de artesania andina:
Tipo: ${cotizacion?.tipo?.name ?? 'por confirmar'}
Tecnica: ${cotizacion?.tecnica ?? 'por confirmar'}
Origen: ${cotizacion?.origen ?? 'por confirmar'}
Material: ${cotizacion?.material ?? 'por confirmar'}
Precio USD: ${cotizacion?.precioEstimadoUsd ?? 'por confirmar'}
Precio PEN: ${cotizacion?.precioEstimadoSoles ?? 'por confirmar'}
Analisis IA:
$analysis
''';
  }

  List<CotizacionChatMessage> _replaceLastAssistant(
    String text, {
    bool isStreaming = true,
  }) {
    final updated = [...state.chatMessages];
    final index = updated.lastIndexWhere((message) => !message.fromUser);
    if (index == -1) return updated;

    updated[index] = updated[index].copyWith(
      text: text,
      isStreaming: isStreaming,
    );
    return updated;
  }
}

class CotizacionParsedData {
  final TipoArtesania? tipo;
  final String? tecnica;
  final String? origen;
  final String? material;
  final double? precioUsd;
  final double? precioSoles;

  const CotizacionParsedData({
    this.tipo,
    this.tecnica,
    this.origen,
    this.material,
    this.precioUsd,
    this.precioSoles,
  });
}

class CotizacionParser {
  static CotizacionParsedData parse(String text) {
    return CotizacionParsedData(
      tipo: _parseTipo(text),
      tecnica: _extractLine(text, ['tecnica', 'tecnica utilizada']),
      origen: _extractLine(text, ['origen', 'origen regional']),
      material: _extractLine(text, ['materiales', 'material']),
      precioUsd: _extractCurrency(text, ['usd', 'dolar']),
      precioSoles: _extractCurrency(text, ['pen', 'soles', 's/']),
    );
  }

  static TipoArtesania? _parseTipo(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('textil') || lower.contains('tejido')) {
      return TipoArtesania.textil;
    }
    if (lower.contains('ceramica') || lower.contains('arcilla')) {
      return TipoArtesania.ceramica;
    }
    if (lower.contains('joyeria')) return TipoArtesania.joyeria;
    if (lower.contains('tallado') || lower.contains('madera')) {
      return TipoArtesania.tallado;
    }
    if (lower.contains('orfebreria') || lower.contains('plata')) {
      return TipoArtesania.orfebreria;
    }
    return lower.trim().isEmpty ? null : TipoArtesania.otro;
  }

  static String? _extractLine(String text, List<String> labels) {
    final lines = text.split('\n');
    for (final label in labels) {
      final pattern = RegExp(
        '$label\\s*(utilizada)?\\s*[:\\-]\\s*(.+)',
        caseSensitive: false,
      );
      for (final line in lines) {
        final cleanLine = _removeMarkdown(line);
        final match = pattern.firstMatch(_normalize(cleanLine));
        if (match != null) return _valueAfterSeparator(cleanLine);
      }
    }
    return null;
  }

  static double? _extractCurrency(String text, List<String> labels) {
    final lines = text.split('\n');
    for (final line in lines) {
      final clean = _normalize(_removeMarkdown(line));
      if (!labels.any((label) => clean.contains(label))) continue;

      final matches = RegExp(r'(\d+(?:[\.,]\d+)?)').allMatches(clean);
      final values = matches
          .map((match) => double.tryParse(match.group(1)!.replaceAll(',', '.')))
          .whereType<double>()
          .toList();
      if (values.isEmpty) continue;

      return values.reduce((a, b) => a + b) / values.length;
    }
    return null;
  }

  static String _removeMarkdown(String value) {
    return value
        .replaceAll(RegExp(r'^[\s>*#`-]+'), '')
        .replaceAll(RegExp(r'[*#`]'), '')
        .trim();
  }

  static String? _valueAfterSeparator(String value) {
    final colon = value.indexOf(':');
    if (colon >= 0 && colon < value.length - 1) {
      return value.substring(colon + 1).trim();
    }

    final dash = value.indexOf('-');
    if (dash >= 0 && dash < value.length - 1) {
      return value.substring(dash + 1).trim();
    }

    return null;
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }
}

final cotizacionProvider =
    StateNotifierProvider<CotizacionNotifier, CotizacionState>((ref) {
  return sl<CotizacionNotifier>();
});

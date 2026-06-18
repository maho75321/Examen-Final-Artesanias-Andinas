import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/save_chat_message_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/presentation/controllers/chat_controller.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'lab19_test.mocks.dart';

void main() {
  late MockAiChatRepository mockRepository;
  late SendMessageStreamingUseCase sendStreaming;
  late SendMessageUseCase sendMessage;
  late GetChatHistoryUseCase getHistory;
  late SaveChatMessageUseCase saveMessage;

  final tUserMessage = ChatMessageEntity(
    id: 'usr-001',
    text: 'Que es un mate burilado?',
    role: MessageRole.user,
    timestamp: DateTime(2026, 5, 19),
  );

  final tModelMessage = ChatMessageEntity(
    id: 'mdl-001',
    text: 'El mate burilado es una artesania tradicional peruana.',
    role: MessageRole.model,
    timestamp: DateTime(2026, 5, 19),
  );

  setUp(() {
    mockRepository = MockAiChatRepository();
    sendStreaming = SendMessageStreamingUseCase(mockRepository);
    sendMessage = SendMessageUseCase(mockRepository);
    getHistory = GetChatHistoryUseCase(mockRepository);
    saveMessage = SaveChatMessageUseCase(mockRepository);
  });

  group('ChatMessageEntity - reglas de negocio', () {
    test('isFromModel retorna true para mensajes del modelo', () {
      expect(tModelMessage.isFromModel, isTrue);
    });

    test('isFromModel retorna false para mensajes del usuario', () {
      expect(tUserMessage.isFromModel, isFalse);
    });

    test('isNotEmpty retorna false para texto vacio', () {
      final empty = ChatMessageEntity(
        id: 'empty',
        text: '   ',
        role: MessageRole.user,
        timestamp: DateTime.now(),
      );

      expect(empty.isNotEmpty, isFalse);
    });

    test('copyWith actualiza texto y mantiene el rol', () {
      final updated = tModelMessage.copyWith(
        text: 'Nueva respuesta',
        isStreaming: true,
      );

      expect(updated.text, 'Nueva respuesta');
      expect(updated.role, MessageRole.model);
      expect(updated.isStreaming, isTrue);
    });
  });

  group('SendMessageStreamingUseCase - streaming', () {
    test('emite tokens del repositorio correctamente', () async {
      final tokens = ['El mate ', 'burilado ', 'es tradicional.'];
      when(
        mockRepository.sendMessageStreaming(
          message: 'Que es?',
        ),
      ).thenAnswer(
        (_) => Stream.fromIterable(
          tokens.map<Either<Failure, String>>((token) => Right(token)),
        ),
      );

      final emitted = await sendStreaming(
        const SendMessageParams(message: 'Que es?'),
      ).toList();

      expect(emitted.length, 3);
      expect(emitted[0].getOrElse(() => ''), 'El mate ');
    });

    test('emite Left(AiChatFailure) en caso de error', () async {
      const failure = AiChatFailure(message: 'Sin conexion');
      when(
        mockRepository.sendMessageStreaming(
          message: 'test',
        ),
      ).thenAnswer((_) => Stream.value(const Left(failure)));

      final emitted = await sendStreaming(
        const SendMessageParams(message: 'test'),
      ).toList();

      expect(emitted.single.isLeft(), isTrue);
    });
  });

  group('SendMessageUseCase - respuesta completa', () {
    test('retorna ChatMessageEntity cuando el repositorio tiene exito',
        () async {
      when(
        mockRepository.sendMessage(
          message: 'Que es?',
        ),
      ).thenAnswer((_) async => Right(tModelMessage));

      final result = await sendMessage(
        const SendMessageParams(message: 'Que es?'),
      );

      expect(result, Right(tModelMessage));
    });

    test('retorna AiChatFailure cuando Gemini falla', () async {
      const failure = AiChatFailure(message: 'API error 500');
      when(
        mockRepository.sendMessage(
          message: 'test',
        ),
      ).thenAnswer((_) async => const Left(failure));

      final result = await sendMessage(
        const SendMessageParams(message: 'test'),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('GetChatHistoryUseCase - historial Firestore', () {
    test('retorna lista de mensajes del historial', () async {
      when(mockRepository.getChatHistory('user-123')).thenAnswer(
        (_) async => Right([tUserMessage, tModelMessage]),
      );

      final result = await getHistory('user-123');

      expect(result.getOrElse(() => []).length, 2);
    });

    test('retorna FirestoreHistoryFailure si Firestore falla', () async {
      const failure = FirestoreHistoryFailure(message: 'Permission denied');
      when(mockRepository.getChatHistory('user-123')).thenAnswer(
        (_) async => const Left(failure),
      );

      final result = await getHistory('user-123');

      expect(result.isLeft(), isTrue);
    });
  });

  group('ChatNotifier - actividad de extension', () {
    test('inicia con estado vacio', () {
      final notifier = ChatNotifier(
        sendStreaming: sendStreaming,
        getHistory: getHistory,
        saveMessage: saveMessage,
        repository: mockRepository,
      );

      expect(notifier.state.messages, isEmpty);
      expect(notifier.state.isLoading, isFalse);
    });

    test('despues de sendMessage tiene user + model', () async {
      when(
        mockRepository.sendMessageStreaming(
          message: 'Hola Tupac',
        ),
      ).thenAnswer(
        (_) => Stream.value(const Right<Failure, String>('Respuesta Tupac')),
      );
      when(mockRepository.sessionTokenCount).thenReturn(7);

      final notifier = ChatNotifier(
        sendStreaming: sendStreaming,
        getHistory: getHistory,
        saveMessage: saveMessage,
        repository: mockRepository,
      );

      await notifier.sendMessage(
        text: 'Hola Tupac',
        userId: 'user-123',
      );

      expect(notifier.state.messages.length, 2);
      expect(notifier.state.messages.first.role, MessageRole.user);
      expect(notifier.state.messages.last.role, MessageRole.model);
      expect(notifier.state.tokenCount, 7);
    });
  });
}

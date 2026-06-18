import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';

class MockAiChatRepository extends Mock implements AiChatRepository {
  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage({
    required String message,
    String? productContext,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #sendMessage,
        [],
        {
          #message: message,
          #productContext: productContext,
        },
      ),
      returnValue: Future<Either<Failure, ChatMessageEntity>>.value(
        const Left(AiChatFailure(message: 'Missing stub')),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, ChatMessageEntity>>.value(
        const Left(AiChatFailure(message: 'Missing stub')),
      ),
    ) as Future<Either<Failure, ChatMessageEntity>>;
  }

  @override
  Stream<Either<Failure, String>> sendMessageStreaming({
    required String message,
    String? productContext,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #sendMessageStreaming,
        [],
        {
          #message: message,
          #productContext: productContext,
        },
      ),
      returnValue: const Stream<Either<Failure, String>>.empty(),
      returnValueForMissingStub:
          const Stream<Either<Failure, String>>.empty(),
    ) as Stream<Either<Failure, String>>;
  }

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory(
    String userId,
  ) {
    return super.noSuchMethod(
      Invocation.method(#getChatHistory, [userId]),
      returnValue: Future<Either<Failure, List<ChatMessageEntity>>>.value(
        const Right([]),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, List<ChatMessageEntity>>>.value(
        const Right([]),
      ),
    ) as Future<Either<Failure, List<ChatMessageEntity>>>;
  }

  @override
  Future<Either<Failure, Unit>> saveMessage({
    required String userId,
    required ChatMessageEntity message,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #saveMessage,
        [],
        {
          #userId: userId,
          #message: message,
        },
      ),
      returnValue: Future<Either<Failure, Unit>>.value(const Right(unit)),
      returnValueForMissingStub:
          Future<Either<Failure, Unit>>.value(const Right(unit)),
    ) as Future<Either<Failure, Unit>>;
  }

  @override
  int get sessionTokenCount {
    return super.noSuchMethod(
      Invocation.getter(#sessionTokenCount),
      returnValue: 0,
      returnValueForMissingStub: 0,
    ) as int;
  }

  @override
  void resetSession() {
    super.noSuchMethod(
      Invocation.method(#resetSession, []),
      returnValue: null,
      returnValueForMissingStub: null,
    );
  }
}

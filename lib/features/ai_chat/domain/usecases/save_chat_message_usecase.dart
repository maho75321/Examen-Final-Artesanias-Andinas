import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/chat_message_entity.dart';
import '../repositories/ai_chat_repository.dart';

class SaveChatMessageParams {
  final String userId;
  final ChatMessageEntity message;

  const SaveChatMessageParams({
    required this.userId,
    required this.message,
  });
}

class SaveChatMessageUseCase {
  final AiChatRepository repository;

  const SaveChatMessageUseCase(this.repository);

  Future<Either<Failure, Unit>> call(SaveChatMessageParams params) {
    return repository.saveMessage(
      userId: params.userId,
      message: params.message,
    );
  }
}

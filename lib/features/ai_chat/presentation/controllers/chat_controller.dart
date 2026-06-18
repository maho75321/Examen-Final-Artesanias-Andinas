import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';
import '../../domain/usecases/save_chat_message_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

class ChatState {
  final List<ChatMessageEntity> messages;
  final bool isLoading;
  final String? error;
  final int tokenCount;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.tokenCount = 0,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isLoading,
    String? error,
    int? tokenCount,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      tokenCount: tokenCount ?? this.tokenCount,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final SendMessageStreamingUseCase _sendStreaming;
  final GetChatHistoryUseCase _getHistory;
  final SaveChatMessageUseCase _saveMessage;
  final AiChatRepository _repository;
  final Uuid _uuid;

  ChatNotifier({
    required SendMessageStreamingUseCase sendStreaming,
    required GetChatHistoryUseCase getHistory,
    required SaveChatMessageUseCase saveMessage,
    required AiChatRepository repository,
    Uuid uuid = const Uuid(),
  })  : _sendStreaming = sendStreaming,
        _getHistory = getHistory,
        _saveMessage = saveMessage,
        _repository = repository,
        _uuid = uuid,
        super(const ChatState());

  Future<void> loadHistory(String userId) async {
    if (userId.isEmpty) return;

    state = state.copyWith(isLoading: true);
    final result = await _getHistory(userId);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (messages) => state = state.copyWith(
        messages: messages,
        isLoading: false,
      ),
    );
  }

  Future<void> sendMessage({
    required String text,
    String? productContext,
    String? userId,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final userMessage = ChatMessageEntity(
      id: _uuid.v4(),
      text: trimmed,
      role: MessageRole.user,
      timestamp: DateTime.now(),
      productId: productContext,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );
    unawaited(_saveIfPossible(userId, userMessage));

    final modelMessageId = _uuid.v4();
    final streamingMessage = ChatMessageEntity(
      id: modelMessageId,
      text: '',
      role: MessageRole.model,
      timestamp: DateTime.now(),
      isStreaming: true,
      productId: productContext,
    );

    state = state.copyWith(
      messages: [...state.messages, streamingMessage],
    );

    final params = SendMessageParams(
      message: trimmed,
      productContext: productContext,
    );
    var accumulated = '';
    var failed = false;

    await for (final chunk in _sendStreaming(params)) {
      chunk.fold(
        (failure) {
          failed = true;
          final updated = state.messages.map((message) {
            if (message.id != modelMessageId) return message;
            return message.copyWith(
              text: 'Error: ${failure.message}',
              isStreaming: false,
            );
          }).toList();

          state = state.copyWith(
            messages: updated,
            isLoading: false,
            error: failure.message,
          );
        },
        (token) {
          accumulated += token;
          final updated = state.messages.map((message) {
            if (message.id != modelMessageId) return message;
            return message.copyWith(text: accumulated);
          }).toList();

          state = state.copyWith(messages: updated);
        },
      );
    }

    if (failed) return;

    final finalMessages = state.messages.map((message) {
      if (message.id != modelMessageId) return message;
      return message.copyWith(
        text: accumulated,
        isStreaming: false,
      );
    }).toList();

    state = state.copyWith(
      messages: finalMessages,
      isLoading: false,
      tokenCount: _repository.sessionTokenCount,
    );

    final modelMessage = finalMessages.firstWhere(
      (message) => message.id == modelMessageId,
    );
    unawaited(_saveIfPossible(userId, modelMessage));
  }

  String exportPlainText() {
    return state.messages.map((message) {
      final sender = message.role == MessageRole.user ? 'Usuario' : 'Tupac';
      return '$sender: ${message.text}';
    }).join('\n\n');
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    _repository.resetSession();
    state = const ChatState();
  }

  Future<void> _saveIfPossible(
    String? userId,
    ChatMessageEntity message,
  ) async {
    if (userId == null || userId.isEmpty || message.text.trim().isEmpty) {
      return;
    }

    final result = await _saveMessage(
      SaveChatMessageParams(
        userId: userId,
        message: message,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (_) {},
    );
  }
}

final chatProvider =
    StateNotifierProvider.autoDispose<ChatNotifier, ChatState>((ref) {
  final repository = sl<AiChatRepository>();

  return ChatNotifier(
    sendStreaming: sl<SendMessageStreamingUseCase>(),
    getHistory: sl<GetChatHistoryUseCase>(),
    saveMessage: sl<SaveChatMessageUseCase>(),
    repository: repository,
  );
});

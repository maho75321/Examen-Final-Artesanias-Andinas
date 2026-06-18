import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../controllers/chat_controller.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String? productContext;
  final String? productName;

  const ChatPage({
    super.key,
    this.productContext,
    this.productName,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentFirebaseUserProvider);
      if (user != null) {
        ref.read(chatProvider.notifier).loadHistory(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final user = ref.watch(currentFirebaseUserProvider);

    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (next.messages.length != (previous?.messages.length ?? 0)) {
        _scrollToBottom();
      }

      final error = next.error;
      if (error != null && error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () => ref.read(chatProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tupac - Asistente IA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (widget.productName != null)
              Text(
                widget.productName!,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                '${chatState.tokenCount} tok',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Exportar conversacion',
            onPressed: chatState.messages.isEmpty
                ? null
                : () => _shareConversation(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Nueva conversacion',
            onPressed: () => ref.read(chatProvider.notifier).reset(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.messages.isEmpty && !chatState.isLoading
                ? _WelcomeWidget(
                    productName: widget.productName,
                    onSuggestion: (text) => _send(text, user?.uid),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: chatState.messages.length,
                    itemBuilder: (_, index) {
                      return MessageBubble(message: chatState.messages[index]);
                    },
                  ),
          ),
          ChatInputBar(
            isLoading: chatState.isLoading,
            onSend: (text) => _send(text, user?.uid),
          ),
        ],
      ),
    );
  }

  void _send(String text, String? userId) {
    ref.read(chatProvider.notifier).sendMessage(
          text: text,
          productContext: widget.productContext,
          userId: userId,
        );
  }

  Future<void> _shareConversation(BuildContext context) async {
    final text = ref.read(chatProvider.notifier).exportPlainText();
    if (text.trim().isEmpty) return;

    await Share.share(
      text,
      subject: 'Conversacion con Tupac',
    );
  }
}

class _WelcomeWidget extends StatelessWidget {
  final String? productName;
  final ValueChanged<String> onSuggestion;

  const _WelcomeWidget({
    this.productName,
    required this.onSuggestion,
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = productName == null
        ? const [
            'Que artesania andina recomiendas para un regalo?',
            'Cual es la diferencia entre ceramica y textil andino?',
            'Como puedo cuidar una pieza artesanal?',
          ]
        : const [
            'Que tecnica artesanal usa esta pieza?',
            'Como puedo cuidar esta artesania?',
            'Hay piezas similares en el catalogo?',
          ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_awesome,
              size: 64,
              color: Color(0xFF8B4513),
            ),
            const SizedBox(height: 16),
            Text(
              productName != null
                  ? 'Preguntame sobre $productName o sobre artesanias andinas.'
                  : 'Hola, soy Tupac. Puedo ayudarte con artesanias andinas.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: suggestions.map((text) {
                return ActionChip(
                  avatar: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(text),
                  onPressed: () => onSuggestion(text),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

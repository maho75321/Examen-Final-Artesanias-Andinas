import 'package:flutter/material.dart';

class ImageQuestionBar extends StatefulWidget {
  final bool isLoading;
  final void Function(String question) onAsk;

  const ImageQuestionBar({
    super.key,
    required this.isLoading,
    required this.onAsk,
  });

  @override
  State<ImageQuestionBar> createState() => _ImageQuestionBarState();
}

class _ImageQuestionBarState extends State<ImageQuestionBar> {
  final _controller = TextEditingController();

  static const _suggestions = [
    'Cuanto podria costar esta pieza?',
    'Como se cuida esta artesania?',
    'Es autentica o industrial?',
    'Para que ocasion es apropiada?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final question = _controller.text.trim();
    if (question.isEmpty || widget.isLoading) return;

    widget.onAsk(question);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, index) {
                  return ActionChip(
                    label: Text(
                      _suggestions[index],
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: widget.isLoading
                        ? null
                        : () => widget.onAsk(_suggestions[index]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Pregunta algo sobre esta artesania...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: widget.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: Colors.teal,
                          ),
                    onPressed: widget.isLoading ? null : _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class FeedbackCard extends StatelessWidget {
  const FeedbackCard({
    required this.isCorrect,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
    super.key,
  });

  final bool isCorrect;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect
        ? const Color(0xFF2F6B4F)
        : const Color(0xFF8A3B2E);
    return Card(
      color: isCorrect ? const Color(0xFFE8F2E9) : const Color(0xFFFFEEE9),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_outline : Icons.info_outline,
                  color: color,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    isCorrect ? 'Anda benar!' : 'Belum tepat',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPressed,
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

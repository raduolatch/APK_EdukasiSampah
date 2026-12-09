import 'package:flutter/material.dart';

class ScoreHeader extends StatelessWidget {
  const ScoreHeader({
    required this.score,
    required this.current,
    required this.total,
    super.key,
  });

  final int score;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : current / total;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Skor  $score',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF123D2E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Sampah $current dari $total',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: 'Progres $current dari $total sampah',
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: const Color(0xFFE6E2D9),
                color: const Color(0xFF2F6B4F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

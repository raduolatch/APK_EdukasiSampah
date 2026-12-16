import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bin_type.dart';
import '../models/waste_item.dart';
import '../services/game_controller.dart';
import '../widgets/bin_tile.dart';
import '../widgets/feedback_card.dart';
import '../widgets/score_header.dart';
import '../widgets/waste_card.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  Future<void> _continue(BuildContext context) async {
    try {
      final finished = await context.read<GameController>().continueGame();
      if (finished && context.mounted) {
        Navigator.pushReplacementNamed(context, '/result');
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Skor tertinggi tidak dapat disimpan: $error')),
      );
      if (context.read<GameController>().isFinished) {
        Navigator.pushReplacementNamed(context, '/result');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final item = controller.currentItem;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilah Sampah'),
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Kembali ke menu awal',
          onPressed: () =>
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
          icon: const Icon(Icons.home_outlined),
        ),
        actions: [
          IconButton(
            tooltip: 'Cara bermain',
            onPressed: () => Navigator.pushNamed(context, '/how-to-play'),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/chat'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('Tanya EcoBot'),
        backgroundColor: const Color(0xFF123D2E),
        foregroundColor: Colors.white,
      ),
      body: item == null
          ? const Center(child: Text('Mulai permainan baru dari halaman awal.'))
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
                children: [
                  ScoreHeader(
                    score: controller.score,
                    current: controller.progress,
                    total: controller.totalItems,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Pilih tong yang sesuai',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF123D2E),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DraggableWasteCard(
                    item: item,
                    enabled: !controller.feedbackVisible,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Seret sampah ke tong atau ketuk salah satu tong.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF53635A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    itemCount: BinType.values.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 118,
                        ),
                    itemBuilder: (context, index) {
                      final type = BinType.values[index];
                      return BinTile(
                        type: type,
                        enabled: !controller.feedbackVisible,
                        isWrong:
                            controller.feedbackVisible &&
                            !controller.lastAnswerCorrect &&
                            controller.wrongBin == type,
                        isCorrect:
                            controller.feedbackVisible &&
                            (controller.lastAnswerCorrect ||
                                (controller.canContinue &&
                                    !controller.lastAnswerCorrect)) &&
                            item.binType == type,
                        onTap: () => controller.submitAnswer(type),
                        onDrop: (WasteItem _) => controller.submitAnswer(type),
                      );
                    },
                  ),
                  if (controller.feedbackVisible) ...[
                    const SizedBox(height: 16),
                    FeedbackCard(
                      isCorrect: controller.lastAnswerCorrect,
                      message: controller.lastAnswerCorrect
                          ? 'Alasannya: ${item.explanation}'
                          : controller.canRetry
                          ? 'Belum tepat. Perhatikan jenis bahannya, lalu pilih '
                                'tong lain. Kamu masih punya satu kali percobaan.'
                          : 'Jawaban yang benar: tong ${item.binType.colorName} '
                                '(${item.binType.label}). ${item.explanation}',
                      buttonLabel: controller.canContinue
                          ? 'Lanjut'
                          : 'Coba lagi',
                      onPressed: controller.canContinue
                          ? () => _continue(context)
                          : controller.tryAgain,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _DraggableWasteCard extends StatelessWidget {
  const _DraggableWasteCard({required this.item, required this.enabled});

  final WasteItem item;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return WasteCard(item: item);
    return Draggable<WasteItem>(
      data: item,
      maxSimultaneousDrags: 1,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width - 32,
          child: WasteCard(item: item, compact: true),
        ),
      ),
      childWhenDragging: WasteCard(item: item, isDragging: true),
      child: WasteCard(item: item),
    );
  }
}

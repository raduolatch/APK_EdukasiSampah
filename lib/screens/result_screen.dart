import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bin_type.dart';
import '../services/game_controller.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final mistaken = controller.mostMistakenItem;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil permainan'),
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Kembali ke menu awal',
          onPressed: () =>
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
          icon: const Icon(Icons.home_outlined),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/chat'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('Tanya EcoBot'),
        backgroundColor: const Color(0xFF123D2E),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 104),
          children: [
            Text(
              'Permainan selesai',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 22),
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.75, end: 1),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 184,
                  height: 184,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE5EFE4),
                    border: Border.all(
                      color: const Color(0xFF2F6B4F),
                      width: 5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${controller.score}',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 50),
                      ),
                      const Text('POIN'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '${controller.correctCount} dari ${controller.totalItems} sampah benar',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF123D2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Skor tertinggi: ${controller.highScore}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: mistaken == null
                    ? const Text(
                        'Tidak ada jawaban yang perlu dicoba ulang. Hebat, '
                        'kamu memilah semua sampah dengan tepat!',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sampah yang paling sering tertukar',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${mistaken.icon}  ${mistaken.name} '
                            '(dicoba ${controller.mostMistakenCount} kali)',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tong yang benar: ${mistaken.binType.colorName} · '
                            '${mistaken.binType.label}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2F6B4F),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                controller.startNewGame();
                Navigator.pushReplacementNamed(context, '/play');
              },
              icon: const Icon(Icons.replay),
              label: const Text('Main lagi'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/chat'),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Tanya EcoBot'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: const Color(0xFF123D2E),
                side: const BorderSide(color: Color(0xFF123D2E)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              ),
              icon: const Icon(Icons.home_outlined),
              label: const Text('Kembali ke menu awal'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: const Color(0xFF123D2E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

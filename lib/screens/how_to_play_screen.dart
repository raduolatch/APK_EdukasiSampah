import 'package:flutter/material.dart';

import '../models/bin_type.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cara bermain')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Pilah dengan tepat',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih salah satu dari 10 sampah acak. Seret kartu ke tong yang sesuai, '
            'atau ketuk tong untuk memilih. Jawaban benar pada percobaan pertama '
            'mendapat 10 poin. Jika salah, kamu punya satu kali percobaan ulang; '
            'jawaban benar setelah mencoba ulang mendapat 5 poin. Jika masih salah, '
            'jawaban dan penjelasannya akan ditampilkan tanpa mendapat poin.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          for (final type in BinType.values) ...[
            _BinGuideTile(type: type),
            const SizedBox(height: 12),
          ],
          Card(
            color: const Color(0xFFF2EFE6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Catatan: contoh pemilahan dapat berbeda menurut fasilitas dan '
                'aturan daerah. Periksa panduan pengelola sampah setempat.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.45,
                  color: const Color(0xFF34463C),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}

class _BinGuideTile extends StatelessWidget {
  const _BinGuideTile({required this.type});

  final BinType type;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tong ${type.colorName}, ${type.label}. ${type.examples}',
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          minVerticalPadding: 16,
          leading: CircleAvatar(
            backgroundColor: type.color,
            foregroundColor: type.foregroundColor,
            child: Icon(type.icon),
          ),
          title: Text(
            '${type.colorName} · ${type.label}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(type.examples),
        ),
      ),
    );
  }
}

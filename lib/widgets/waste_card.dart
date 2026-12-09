import 'package:flutter/material.dart';

import '../models/waste_item.dart';

class WasteCard extends StatelessWidget {
  const WasteCard({
    required this.item,
    this.compact = false,
    this.isDragging = false,
    super.key,
  });

  final WasteItem item;
  final bool compact;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: isDragging ? 0.35 : 1,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.all(compact ? 14 : 22),
          child: Row(
            children: [
              Container(
                width: compact ? 58 : 78,
                height: compact ? 58 : 78,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2EFE6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.icon,
                  style: TextStyle(fontSize: compact ? 32 : 44),
                  semanticsLabel: item.name,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF123D2E),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      compact ? 'Seret ke tong yang sesuai' : 'Sampah apa ini?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF52625A),
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact)
                const Icon(Icons.open_with, color: Color(0xFF718078)),
            ],
          ),
        ),
      ),
    );
  }
}

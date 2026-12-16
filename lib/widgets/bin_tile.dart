import 'package:flutter/material.dart';

import '../models/bin_type.dart';
import '../models/waste_item.dart';

class BinTile extends StatelessWidget {
  const BinTile({
    required this.type,
    required this.onTap,
    required this.onDrop,
    this.isWrong = false,
    this.isCorrect = false,
    this.enabled = true,
    super.key,
  });

  final BinType type;
  final VoidCallback? onTap;
  final ValueChanged<WasteItem> onDrop;
  final bool isWrong;
  final bool isCorrect;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final title = isWrong
        ? 'Bukan di sini'
        : isCorrect
        ? 'Tong yang tepat'
        : type.label;
    final showStatus = isWrong || isCorrect;
    final background = isWrong ? const Color(0xFFFFE7E2) : type.color;
    final foreground = isWrong ? const Color(0xFF812D23) : type.foregroundColor;

    return DragTarget<WasteItem>(
      onWillAcceptWithDetails: (_) => enabled,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;
        return Semantics(
          button: true,
          enabled: enabled,
          label:
              '${type.colorName}, tong ${type.label}. ${type.examples}'
              '${isWrong ? '. Bukan di sini' : ''}'
              '${isCorrect ? '. Tong yang tepat' : ''}',
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(20),
            elevation: hovering ? 5 : 1,
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                constraints: const BoxConstraints(minHeight: 112),
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: showStatus ? 8 : 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hovering ? Colors.white : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      type.icon,
                      size: showStatus ? 24 : 28,
                      color: foreground,
                    ),
                    SizedBox(height: showStatus ? 4 : 7),
                    Text(
                      '${type.colorName} · ${type.label}',
                      textAlign: TextAlign.center,
                      maxLines: showStatus ? 2 : null,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        fontSize: showStatus ? 12 : 13,
                      ),
                    ),
                    if (showStatus) ...[
                      const SizedBox(height: 2),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

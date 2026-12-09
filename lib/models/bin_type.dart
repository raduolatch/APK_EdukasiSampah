import 'package:flutter/material.dart';

enum BinType { organic, recyclable, hazardous, residual }

extension BinTypeDetails on BinType {
  String get label => switch (this) {
    BinType.organic => 'Organik',
    BinType.recyclable => 'Anorganik daur ulang',
    BinType.hazardous => 'Berbahaya / B3',
    BinType.residual => 'Residu',
  };

  String get colorName => switch (this) {
    BinType.organic => 'Hijau',
    BinType.recyclable => 'Kuning',
    BinType.hazardous => 'Merah',
    BinType.residual => 'Abu-abu',
  };

  Color get color => switch (this) {
    BinType.organic => const Color(0xFF2F6B4F),
    BinType.recyclable => const Color(0xFFD9A93C),
    BinType.hazardous => const Color(0xFFB5473A),
    BinType.residual => const Color(0xFF6B747C),
  };

  IconData get icon => switch (this) {
    BinType.organic => Icons.eco_outlined,
    BinType.recyclable => Icons.recycling,
    BinType.hazardous => Icons.warning_amber_rounded,
    BinType.residual => Icons.delete_outline,
  };

  Color get foregroundColor => this == BinType.recyclable
      ? const Color(0xFF30240C)
      : Colors.white;

  String get examples => switch (this) {
    BinType.organic => 'Sisa makanan, kulit buah, dan daun',
    BinType.recyclable => 'Botol plastik, kardus, dan kaleng bersih',
    BinType.hazardous => 'Baterai, lampu, dan obat kedaluwarsa',
    BinType.residual => 'Popok, puntung rokok, dan tisu kotor',
  };
}

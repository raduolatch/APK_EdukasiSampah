import 'bin_type.dart';

class WasteItem {
  const WasteItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.binType,
    required this.explanation,
    this.keywords = const [],
    this.localRuleNote,
  });

  final String id;
  final String name;
  final String icon;
  final BinType binType;
  final String explanation;
  final List<String> keywords;
  final String? localRuleNote;
}

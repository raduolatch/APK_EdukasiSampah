import '../data/waste_data.dart';
import '../models/waste_item.dart';
import 'chat_service.dart';
import '../models/bin_type.dart';

class RuleBasedChatService implements ChatService {
  static const _offTopicReply =
      'Maaf, EcoBot hanya membahas pemilahan sampah. '
      'Coba tanyakan “Baterai bekas masuk mana?” atau “Apa contoh sampah organik?”';

  @override
  Future<String> answer(String question) async {
    final normalized = question.toLowerCase().trim();
    if (normalized.isEmpty) return _offTopicReply;

    WasteItem? matchedItem;
    var matchedLength = 0;
    for (final item in wasteData) {
      final terms = [item.name, ...item.keywords];
      for (final term in terms) {
        if (term.length > matchedLength &&
            normalized.contains(term.toLowerCase())) {
          matchedItem = item;
          matchedLength = term.length;
        }
      }
    }
    if (matchedItem != null) {
      final item = matchedItem;
      final note = item.localRuleNote == null ? '' : ' ${item.localRuleNote}';
      return '${item.name} termasuk tong ${item.binType.colorName} '
          '(${item.binType.label}). ${item.explanation}$note';
    }

    if (_containsAny(normalized, ['organik', 'sisa makanan', 'kompos'])) {
      return 'Tong hijau untuk sampah organik seperti sisa makanan, kulit buah, '
          'dan daun. Ikuti juga panduan pengomposan di daerahmu.';
    }
    if (_containsAny(normalized, ['daur ulang', 'anorganik', 'recycle'])) {
      return 'Tong kuning untuk bahan anorganik yang dapat didaur ulang, '
          'misalnya botol plastik, kardus, dan kaleng yang kosong serta bersih.';
    }
    if (_containsAny(normalized, ['b3', 'berbahaya', 'limbah beracun'])) {
      return 'Tong merah untuk sampah berbahaya/B3 seperti baterai, lampu, '
          'dan obat kedaluwarsa. Serahkan ke titik pengumpulan khusus bila tersedia.';
    }
    if (_containsAny(normalized, ['residu', 'sampah sisa'])) {
      return 'Tong abu-abu untuk residu yang tidak dapat didaur ulang melalui '
          'pemilahan biasa, seperti popok dan tisu kotor.';
    }
    if (_containsAny(normalized, ['warna tong', 'warna tempat sampah', 'warna bin'])) {
      return 'Hijau untuk organik, kuning untuk anorganik daur ulang, merah '
          'untuk berbahaya/B3, dan abu-abu untuk residu.';
    }
    if (_containsAny(normalized, ['aturan daerah', 'aturan setempat', 'berbeda'])) {
      return 'Aturan dan fasilitas pemilahan dapat berbeda antardaerah. '
          'Gunakan panduan pengelola sampah atau pemerintah setempat sebagai acuan.';
    }

    return _offTopicReply;
  }

  bool _containsAny(String text, List<String> terms) =>
      terms.any(text.contains);
}

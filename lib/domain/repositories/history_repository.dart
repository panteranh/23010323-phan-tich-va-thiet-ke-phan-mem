import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:comic_manga_reader/presentation/providers/settings_provider.dart';

class HistoryRepository {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  HistoryRepository(this._ref);

  Future<void> saveReadingHistory({
    required String mangaId,
    required String chapterId,
    required String chapterTitle,
  }) async {
    // 1. Lấy trạng thái cài đặt hiện tại từ bộ não Riverpod
    final settings = _ref.read(settingsProvider);

    // 🟢 LOGIC SWITCH: CHẾ ĐỘ ẨN DANH
    if (settings.incognitoMode) {
      print('Chế độ ẩn danh đang bật: Bỏ qua không lưu lịch sử.');
      return;
    }

    // 🟢 LOGIC SWITCH: ĐỒNG BỘ ĐÁM MÂY
    if (settings.cloudSync) {
      final user = _auth.currentUser;
      if (user != null) {
        try {
          // Lưu lên Firebase Firestore xuyên thiết bị
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('history')
              .doc(mangaId)
              .set({
            'chapterId': chapterId,
            'chapterTitle': chapterTitle,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          print('Đã đồng bộ lịch sử đọc lên Đám mây (Firestore).');
        } catch (e) {
          print('Lỗi đồng bộ đám mây: $e');
        }
      }
    } else {
      // TẮT ĐỒNG BỘ -> Ở đây bạn sẽ viết code lưu vào Local DB (SQLite, Hive hoặc SharedPreferences)
      print('Đồng bộ đám mây tắt: Chỉ lưu lịch sử cục bộ tại máy (Local).');
      final prefs = _ref.read(sharedPreferencesProvider);
      await prefs.setString('local_hist_$mangaId', chapterId);
    }
  }
}

// Khai báo Provider toàn cục để gọi ở các màn hình (ví dụ gọi tại ReaderScreen)
final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref);
});
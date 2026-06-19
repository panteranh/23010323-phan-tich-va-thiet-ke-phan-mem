import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:comic_manga_reader/presentation/providers/settings_provider.dart';

class NotificationService {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  NotificationService(this._ref);

  DidReceiveNotificationResponseCallback? get _onDidReceiveNotificationResponse => null;

  Future<void> initNotification() async {
    // Xin quyền thông báo từ thiết bị
    await FirebaseMessaging.instance.requestPermission();

    // Cấu hình hiển thị thông báo cục bộ dạng Pop-up (Android)
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    // ✅ Fixed: Use named parameter 'initializationSettings'
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );

    // Lắng nghe dữ liệu thông báo đổ về khi app đang mở (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleIncomingNotification(message);
    });
  }

  void _handleIncomingNotification(RemoteMessage message) async {
    final settings = _ref.read(settingsProvider);

    // 🟢 LOGIC SWITCH: CHẾ ĐỘ KHÔNG LÀM PHIỀN (23:00 - 06:00)
    if (settings.doNotDisturb) {
      final currentHour = DateTime.now().hour;
      if (currentHour >= 23 || currentHour < 6) {
        print('Đang trong khung giờ Không làm phiền ($currentHour h): Chặn thông báo.');
        return;
      }
    }

    // Đọc loại thông báo gửi về từ Server
    final notificationType = message.data['type']; // 'new_chapter' hoặc 'comment'

    // 🟢 LOGIC SWITCH: TRUYỆN CÓ CHƯƠNG MỚI
    if (notificationType == 'new_chapter' && !settings.notifyNewChapter) {
      print('User tắt nhận thông báo chương mới: Chặn.');
      return;
    }

    // 🟢 LOGIC SWITCH: TƯƠNG TÁC BÌNH LUẬN
    if (notificationType == 'comment' && !settings.notifyComments) {
      print('User tắt nhận thông báo bình luận: Chặn.');
      return;
    }

    // NẾU VƯỢT QUA HẾT CÁC VÒNG LỌC TRÊN -> HIỂN THỊ POP-UP
    const androidDetails = AndroidNotificationDetails(
      'comic_reader_channel',
      'Thông báo Ứng dụng',
      importance: Importance.max,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      // ✅ Fixed: Use named parameters
      id: message.hashCode,
      title: message.notification?.title ?? 'Thông báo mới',
      body: message.notification?.body ?? '',
      notificationDetails: notificationDetails,
      // payload: Optional, you can add data here if needed
    );
  }
}

// Khai báo Provider toàn cục
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});
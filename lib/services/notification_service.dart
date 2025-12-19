import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:audioplayers/audioplayers.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static final AudioPlayer _audioPlayer = AudioPlayer();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);
  }

  // JADWALKAN NOTIFIKASI BESOK
  static Future<void> scheduleDailyReminder() async {
    // Set waktu besok jam 8 pagi atau 24 jam dari sekarang
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = now.add(const Duration(hours: 24)); // 24 Jam dari klaim

    await _notifications.zonedSchedule(
      0,
      '💰 DAILY SUPPLY DROP READY!',
      'Tap to claim your 100 Coins. Don\'t miss out!',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reward_channel',
          'Daily Rewards',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // PUTAR SUARA (Online URL)
  static Future<void> playSuccessSound() async {
    // Suara klaim berhasil
    await _audioPlayer.play(UrlSource('https://files.catbox.moe/dug6n3.mp3'));
  }
  
  static Future<void> playNotificationSound() async {
    // Suara notif (opsional dipanggil manual)
    await _audioPlayer.play(UrlSource('https://files.catbox.moe/q48enb.mp3'));
  }
}

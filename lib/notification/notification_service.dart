import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../home/task_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'kwajak_assignment_channel';

  // SharedPreferences 키
  static const String _allNotificationsKey = 'all_notifications';
  static const String _dayBeforeKey = 'day_before_notification';
  static const String _hourBeforeKey = 'hour_before_notification';
  static const String _halfHourBeforeKey = 'half_hour_before_notification';

  // 기본 설정값
  static Future<bool> getAllNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_allNotificationsKey) ?? true;
  }

  static Future<bool> getDayBeforeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_dayBeforeKey) ?? true;
  }

  static Future<bool> getHourBeforeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hourBeforeKey) ?? true;
  }

  static Future<bool> getHalfHourBeforeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_halfHourBeforeKey) ?? true;
  }

  // 설정값 저장
  static Future<void> setAllNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_allNotificationsKey, value);
  }

  static Future<void> setDayBeforeNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dayBeforeKey, value);
  }

  static Future<void> setHourBeforeNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hourBeforeKey, value);
  }

  static Future<void> setHalfHourBeforeNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_halfHourBeforeKey, value);
  }

  // 알림 초기화
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    // 한국 시간 기준
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(),
    );

    await _notifications.initialize(settings: settings);

    // Android 13 이상 알림 권한 요청
   // Android 13 이상 알림 권한 및 정확한 알람 권한 요청
final androidPlugin = _notifications
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

// 일반 알림 권한
await androidPlugin?.requestNotificationsPermission();

// 정확한 알람 권한
await androidPlugin?.requestExactAlarmsPermission();
  }

  // 과제별 알림 ID
  // Android 정수 범위 초과 방지
  static int _dayBeforeId(Assignment task) {
    return (task.notificationId % 600000000) * 3;
  }

  static int _hourBeforeId(Assignment task) {
    return (task.notificationId % 600000000) * 3 + 1;
  }

  static int _halfHourBeforeId(Assignment task) {
    return (task.notificationId % 600000000) * 3 + 2;
  }

  // 과제 알림 예약
  static Future<void> scheduleTask(Assignment task) async {
    // 기존 알림 취소
    await cancelTask(task);

    // 전체 알림 OFF
    if (!await getAllNotifications()) {
      print('전체 알림이 OFF 상태입니다.');
      await checkPendingNotifications();
      return;
    }

    // 완료된 과제는 알림 예약하지 않음
    if (task.completed) {
      print('${task.title}: 완료된 과제입니다.');
      await checkPendingNotifications();
      return;
    }

    final now = DateTime.now();

    // 알림 시간 계산
    final dayBefore = task.deadline.subtract(
      const Duration(days: 1),
    );

    final hourBefore = task.deadline.subtract(
      const Duration(hours: 1),
    );

    final halfHourBefore = task.deadline.subtract(
      const Duration(minutes: 30),
    );

    // 전날 알림
    if (await getDayBeforeNotification()) {
      if (dayBefore.isAfter(now)) {
        await _scheduleNotification(
          id: _dayBeforeId(task),
          title: '📚 콰작! 과제 마감 하루 전',
          body: '${task.title} 과제 제출이 내일입니다! 미리 준비해 보세요.',
          scheduledDate: dayBefore,
        );
      }
    }

    // 1시간 전 알림
    if (await getHourBeforeNotification()) {
      if (hourBefore.isAfter(now)) {
        await _scheduleNotification(
          id: _hourBeforeId(task),
          title: '⏰ 콰작! 마감 1시간 전',
          body: '${task.title} 과제 제출까지 1시간 남았습니다!',
          scheduledDate: hourBefore,
        );
      }
    }

    // 30분 전 알림
    if (await getHalfHourBeforeNotification()) {
      if (halfHourBefore.isAfter(now)) {
        await _scheduleNotification(
          id: _halfHourBeforeId(task),
          title: '🚨 콰작! 마감 30분 전',
          body: '${task.title} 과제 제출까지 30분 남았습니다! 얼른 시작하세요!',
          scheduledDate: halfHourBefore,
        );
      }
    }

    // 예약 알림 확인
    await checkPendingNotifications();
  }

  // 실제 알림 예약
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final scheduledTime = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        '콰작 과제 알림',
        channelDescription: '과제 마감기한을 알려주는 알림입니다.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      notificationDetails: notificationDetails,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
    );

    print('알림 예약 요청');
    print('ID: $id');
    print('제목: $title');
    print('예약 시간: $scheduledTime');
  }

  // 과제에 해당하는 알림 모두 취소
  static Future<void> cancelTask(Assignment task) async {
    await _notifications.cancel(id: _dayBeforeId(task));
    await _notifications.cancel(id: _hourBeforeId(task));
    await _notifications.cancel(id: _halfHourBeforeId(task));
  }

  // 예약된 알림 확인
  static Future<void> checkPendingNotifications() async {
    final pending =
        await _notifications.pendingNotificationRequests();

    print('========== 예약 알림 확인 ==========');
    print('예약된 알림 개수: ${pending.length}');

    for (final notification in pending) {
      print(
        'ID: ${notification.id}, '
        '제목: ${notification.title}, '
        '내용: ${notification.body}',
      );
    }

    print('==================================');
  }

  // 과제 목록 전체 알림 복구 및 재예약
  static Future<void> rescheduleAll(List<Assignment> tasks) async {
    for (final task in tasks) {
      await scheduleTask(task);
    }

    await checkPendingNotifications();
  }
}
import 'package:flutter/material.dart';

import 'common/app_theme.dart';
import 'home/task_model.dart';
import 'notification/notification_service.dart';

class NotificationSettingPage extends StatefulWidget {
  final List<Assignment> tasks;

  const NotificationSettingPage({
    super.key,
    required this.tasks,
  });

  @override
  State<NotificationSettingPage> createState() =>
      _NotificationSettingPageState();
}

class _NotificationSettingPageState
    extends State<NotificationSettingPage> {
  bool _allNotifications = true;
  bool _dayBefore = true;
  bool _hourBefore = true;
  bool _halfHourBefore = true;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // 저장된 설정 불러오기
  Future<void> _loadSettings() async {
    final all =
        await NotificationService.getAllNotifications();

    final day =
        await NotificationService.getDayBeforeNotification();

    final hour =
        await NotificationService.getHourBeforeNotification();

    final halfHour =
        await NotificationService.getHalfHourBeforeNotification();

    if (!mounted) return;

    setState(() {
      _allNotifications = all;
      _dayBefore = day;
      _hourBefore = hour;
      _halfHourBefore = halfHour;
      _isLoading = false;
    });
  }

  // 알림 설정 변경
  Future<void> _updateNotifications({
    bool? all,
    bool? day,
    bool? hour,
    bool? halfHour,
  }) async {
    setState(() {
      if (all != null) {
        _allNotifications = all;
      }

      if (day != null) {
        _dayBefore = day;
      }

      if (hour != null) {
        _hourBefore = hour;
      }

      if (halfHour != null) {
        _halfHourBefore = halfHour;
      }
    });

    // 전체 알림 저장
    if (all != null) {
      await NotificationService.setAllNotifications(all);
    }

    // 전날 알림 저장
    if (day != null) {
      await NotificationService.setDayBeforeNotification(day);
    }

    // 1시간 전 알림 저장
    if (hour != null) {
      await NotificationService.setHourBeforeNotification(hour);
    }

    // 30분 전 알림 저장
    if (halfHour != null) {
      await NotificationService.setHalfHourBeforeNotification(
        halfHour,
      );
    }

    // 변경된 설정으로 알림 재예약
    await NotificationService.rescheduleAll(widget.tasks);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.brown,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppColors.brown,
        ),
        title: const Text(
          '알림 설정',
          style: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            '과제 알림',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.brown,
            ),
          ),

          const SizedBox(height: 10),

          // 전체 알림
          _buildSettingCard(
            child: SwitchListTile(
              value: _allNotifications,
              activeThumbColor: AppColors.brown,
              title: const Text(
                '전체 알림',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                '과제 마감 알림을 켜거나 끕니다.',
              ),
              onChanged: (value) {
                _updateNotifications(all: value);
              },
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            '알림 시점',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.brown,
            ),
          ),

          const SizedBox(height: 10),

          _buildSettingCard(
            child: Column(
              children: [
                // 전날 알림
                SwitchListTile(
                  value: _dayBefore,
                  activeThumbColor: AppColors.brown,
                  title: const Text('전날 알림'),
                  subtitle: const Text(
                    '과제 마감 하루 전에 알려줍니다.',
                  ),
                  onChanged: _allNotifications
                      ? (value) {
                          _updateNotifications(day: value);
                        }
                      : null,
                ),

                const Divider(),

                // 1시간 전 알림
                SwitchListTile(
                  value: _hourBefore,
                  activeThumbColor: AppColors.brown,
                  title: const Text('1시간 전 알림'),
                  subtitle: const Text(
                    '과제 마감 1시간 전에 알려줍니다.',
                  ),
                  onChanged: _allNotifications
                      ? (value) {
                          _updateNotifications(hour: value);
                        }
                      : null,
                ),

                const Divider(),

                // 30분 전 알림
                SwitchListTile(
                  value: _halfHourBefore,
                  activeThumbColor: AppColors.brown,
                  title: const Text('30분 전 알림'),
                  subtitle: const Text(
                    '과제 마감 30분 전에 알려줍니다.',
                  ),
                  onChanged: _allNotifications
                      ? (value) {
                          _updateNotifications(halfHour: value);
                        }
                      : null,
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            '전체 알림을 끄면 모든 과제 알림이 중지됩니다.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }

  // 설정 카드
  Widget _buildSettingCard({
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

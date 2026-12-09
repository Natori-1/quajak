
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'common/app_theme.dart';
import 'common/app_card.dart';
import 'login/login_page.dart';
import 'home/task_model.dart';
import 'notification_setting_page.dart';

class SettingPage extends StatelessWidget {
  final ValueChanged<ThemeMode> onThemeChanged;
  final List<Assignment> tasks;

  const SettingPage({
    super.key,
    required this.onThemeChanged,
    required this.tasks,
  });

  // 안내 팝업
  void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                '확인',
                style: TextStyle(color: AppColors.brown),
              ),
            ),
          ],
        );
      },
    );
  }

  // 테마 설정 팝업
  void _showThemeDialog(BuildContext context) {
    final currentMode =
        Theme.of(context).brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final isDark = currentMode == ThemeMode.dark;

        final surface =
            Theme.of(sheetContext).colorScheme.surface;
        final textColor =
            Theme.of(sheetContext).colorScheme.onSurface;
        final primary =
            Theme.of(sheetContext).colorScheme.primary;

        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.gray.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '화면 테마',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '콰작!의 분위기를 선택해 보세요.',
                          style: TextStyle(
                            fontSize: 13,
                            color: textColor.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.palette_outlined,
                      color: primary,
                      size: 26,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: _themeOption(
                      title: '라이트 모드',
                      subtitle: '따뜻하고 포근하게',
                      icon: Icons.wb_sunny_rounded,
                      selected: !isDark,
                      onTap: () {
                        onThemeChanged(ThemeMode.light);
                        Navigator.pop(sheetContext);
                      },
                      dark: false,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _themeOption(
                      title: '다크 모드',
                      subtitle: '차분하고 편안하게',
                      icon: Icons.nightlight_round,
                      selected: isDark,
                      onTap: () {
                        onThemeChanged(ThemeMode.dark);
                        Navigator.pop(sheetContext);
                      },
                      dark: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  '선택한 테마는 자동으로 저장됩니다.',
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor.withOpacity(0.5),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 테마 선택 카드
  Widget _themeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    required bool dark,
  }) {
    final background = dark
        ? const Color(0xFF292321)
        : const Color(0xFFFFF8F5);

    final cardColor = dark
        ? const Color(0xFF49372F)
        : const Color(0xFFF9E9DC);

    final textColor = dark
        ? const Color(0xFFFFF1E8)
        : const Color(0xFF49372F);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.brown
                : AppColors.gray.withOpacity(0.3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: AppColors.brown,
                  size: 23,
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.brown,
                    size: 20,
                  ),
              ],
            ),

            const SizedBox(height: 17),

            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.brown,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: textColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Container(
                    height: 23,
                    decoration: BoxDecoration(
                      color: textColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Container(
                    height: 23,
                    decoration: BoxDecoration(
                      color: textColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 13),

            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              style: TextStyle(
                color: textColor.withOpacity(0.6),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 로그아웃
  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('로그아웃'),
          content: const Text('정말 로그아웃하시겠어요?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),

            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  await FirebaseAuth.instance.signOut();

                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginPage(),
                    ),
                    (route) => false,
                  );
                } catch (e) {
                  debugPrint('로그아웃 오류: $e');

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('로그아웃에 실패했습니다.'),
                    ),
                  );
                }
              },
              child: const Text(
                '로그아웃',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          '설정',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        // 프로필
        AppCard(
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.cream,
                child: Icon(
                  Icons.person,
                  size: 35,
                  color: AppColors.brown,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: FutureBuilder<
                    DocumentSnapshot<Map<String, dynamic>>>(
                  future: user == null
                      ? null
                      : FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .get(),
                  builder: (context, snapshot) {
                    final data = snapshot.data?.data();

                    final name =
                        data?['name'] as String? ?? '콰작 사용자';

                    final email = user?.email ?? '';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snapshot.connectionState ==
                                  ConnectionState.waiting
                              ? '불러오는 중...'
                              : name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              IconButton(
                onPressed: () {
                  _showInfo(
                    context,
                    '내 프로필',
                    '콰작!과 함께 과제를 관리해 보세요.',
                  );
                },
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.brown,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // 앱 설정
        const Text(
          '앱 설정',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.brown,
          ),
        ),

        const SizedBox(height: 10),

        AppCard(
          child: Column(
            children: [
              // 알림 설정
              SettingItem(
                icon: Icons.notifications_none,
                title: '알림 설정',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          NotificationSettingPage(
                        tasks: tasks,
                      ),
                    ),
                  );
                },
              ),

              // 테마 설정
              SettingItem(
                icon: Icons.palette_outlined,
                title: '테마 설정',
                onTap: () {
                  _showThemeDialog(context);
                },
              ),

              // 공지사항
              SettingItem(
                icon: Icons.campaign_outlined,
                title: '공지사항',
                onTap: () {
                  _showInfo(
                    context,
                    '공지사항',
                    '콰작!을 이용해 주셔서 감사합니다.\n'
                    '더 나은 서비스를 위해 노력하겠습니다!',
                  );
                },
              ),

              // 앱 정보
              SettingItem(
                icon: Icons.info_outline,
                title: '앱 정보',
                onTap: () {
                  _showInfo(
                    context,
                    '콰작!',
                    '과제를 작살낸다!\n버전 1.0.0',
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // 계정 관리
        const Text(
          '계정 관리',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.brown,
          ),
        ),

        const SizedBox(height: 10),

        AppCard(
          child: SettingItem(
            icon: Icons.logout,
            title: '로그아웃',
            color: Colors.redAccent,
            onTap: () => _logout(context),
          ),
        ),

        const SizedBox(height: 25),

        const Center(
          child: Text(
            '콰작! · 과제를 작살낸다',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.gray,
            ),
          ),
        ),
      ],
    );
  }
}

// 설정 항목 위젯
class SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  const SettingItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = AppColors.brown,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 55,
        child: Row(
          children: [
            Icon(icon, color: color),

            const SizedBox(width: 15),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: AppColors.gray,
            ),
          ],
        ),
      ),
    );
  }
}

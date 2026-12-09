
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

import 'common/app_theme.dart';
import 'common/bottom_nav.dart';

import 'home/home_page.dart';
import 'home/task_model.dart';
import 'calendar/calendar_page.dart';
import 'cookie/cookie_page.dart';
import 'setting_page.dart';
import 'login/login_page.dart';
import 'notification/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.initialize();

  // 앱 실행 전에 저장된 테마 불러오기
  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('themeMode');

  final initialThemeMode =
      savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;

  runApp(
    KwazakApp(initialThemeMode: initialThemeMode),
  );
}
class KwazakApp extends StatefulWidget {
  final ThemeMode initialThemeMode;

  const KwazakApp({
    super.key,
    required this.initialThemeMode,
  });

  @override
  State<KwazakApp> createState() => _KwazakAppState();
}

class _KwazakAppState extends State<KwazakApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  // 테마 변경 및 저장
  Future<void> _changeTheme(ThemeMode mode) async {
    setState(() {
      _themeMode = mode;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'themeMode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const LoginPage(),
      routes: {
        '/main': (context) => MainPage(
              onThemeChanged: _changeTheme,
            ),
      },
    );
  }
}

class MainPage extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const MainPage({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  final List<Assignment> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // 현재 로그인한 사용자의 과제 불러오기
  Future<void> _loadTasks() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc('current')
          .get();

      if (!doc.exists) return;

      final data = doc.data();
      final savedData = data?['items'];

      if (savedData is! List) return;

      final loadedTasks = savedData.map((item) {
        return Assignment.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _tasks
          ..clear()
          ..addAll(loadedTasks);
      });

      await NotificationService.rescheduleAll(_tasks);
    } catch (e) {
      debugPrint('과제 불러오기 실패: $e');
    }
  }

  // 현재 사용자의 과제를 Firestore에 저장
  Future<void> _saveTasks() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final taskData = _tasks.map((task) {
        return task.toJson();
      }).toList();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc('current')
          .set({
        'items': taskData,
      });

      debugPrint('과제 저장 성공');
    } catch (e) {
      debugPrint('과제 저장 실패: $e');
    }
  }

  // 과제 변경 시 화면 갱신 및 서버 저장, 알림 재예약
  Future<void> _refreshTasks() async {
    setState(() {});

    // 과제 저장
    await _saveTasks();

    // 변경된 과제 기준으로 알림 다시 예약
    await NotificationService.rescheduleAll(_tasks);

    debugPrint('과제 저장 및 알림 재예약 완료');
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        tasks: _tasks,
        onTasksChanged: _refreshTasks,
      ),

      CalendarPage(
        tasks: _tasks,
      ),

      const CookiePage(),

      SettingPage(
        onThemeChanged: widget.onThemeChanged,
        tasks: _tasks,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}

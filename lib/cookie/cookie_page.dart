
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 저장된 쿠키 메시지를 화면에 전달하는 변수
final ValueNotifier<List<String>> savedCookieMessages =
    ValueNotifier<List<String>>([]);

// 쿠키함 페이지
class CookiePage extends StatefulWidget {
  const CookiePage({super.key});

  @override
  State<CookiePage> createState() => _CookiePageState();
}

class _CookiePageState extends State<CookiePage> {
  @override
  void initState() {
    super.initState();
    _loadSavedCookies();
  }

  // 저장된 쿠키 불러오기
  Future<void> _loadSavedCookies() async {
    final prefs = await SharedPreferences.getInstance();

    savedCookieMessages.value =
        prefs.getStringList('saved_cookies') ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Text(
              '나의 쿠키함',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              '콰작!이 모아준 작은 응원들을 확인해 봐.',
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 22),

            // 쿠키함 안내 카드
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: theme.dividerColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withOpacity(
                      theme.brightness == Brightness.dark
                          ? 0.04
                          : 0.07,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    '🥠',
                    style: TextStyle(fontSize: 48),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '오늘도 수고했어!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '과제를 완료하고 행운의 메시지를 모아 봐.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Text(
              '모아둔 쿠키',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 12),

            // 저장된 쿠키 목록
            ValueListenableBuilder<List<String>>(
              valueListenable: savedCookieMessages,
              builder: (context, cookies, child) {
                // 저장된 쿠키가 없을 때
                if (cookies.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 35,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: theme.dividerColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.cookie_outlined,
                          size: 42,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '아직 모아둔 쿠키가 없어.',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          '과제를 모두 완료하고 첫 쿠키를 받아 봐!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // 저장된 쿠키가 있을 때
                return Column(
                  children: cookies.reversed.map((message) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.dividerColor,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withOpacity(
                              theme.brightness == Brightness.dark
                                  ? 0.03
                                  : 0.06,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Text(
                            '🥠',
                            style: TextStyle(fontSize: 32),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Text(
                              message,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// 포춘쿠키 애니메이션 팝업
// ======================================================

class FortuneCookieDialog extends StatefulWidget {
  const FortuneCookieDialog({super.key});

  @override
  State<FortuneCookieDialog> createState() =>
      _FortuneCookieDialogState();
}

class _FortuneCookieDialogState
    extends State<FortuneCookieDialog> {
  int _tapCount = 0;

  late final String _message;

  final List<String> _messages = [
    '오늘도 해냈어! 정말 대단해!',
    '작은 노력도 모이면 큰 결과가 돼!',
    '오늘의 너는 어제보다 더 성장했어!',
    '모든 과제를 끝낸 너에게 박수를!',
    '고생 많았어. 오늘은 마음 편히 쉬어!',
    '포기하지 않은 네가 오늘의 주인공이야!',
    '앞으로도 너만의 속도로 나아가면 돼!',
    '오늘 하루도 충분히 잘 해냈어!',
  ];

  bool get _isComplete => _tapCount >= 4;

  String get _currentImage {
    if (_tapCount == 0 || _tapCount == 2) {
      return 'assets/images/qwazak1_transparent.png';
    }

    if (_tapCount == 1 || _tapCount == 3) {
      return 'assets/images/qwazak2_transparent.png';
    }

    return 'assets/images/qwazak3_transparent.png';
  }

  @override
  void initState() {
    super.initState();

    _message = _messages[Random().nextInt(_messages.length)];
  }

  // 쿠키 깨뜨리기
  Future<void> _breakCookie() async {
    if (_isComplete) return;

    setState(() {
      _tapCount++;
    });

    // 4번 터치하면 쿠키 저장
    if (_isComplete) {
      await _saveCookie();
    }
  }

  // 쿠키 영구 저장
  Future<void> _saveCookie() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCookies =
        prefs.getStringList('saved_cookies') ?? [];

    savedCookies.add(_message);

    await prefs.setStringList(
      'saved_cookies',
      savedCookies,
    );

    // 쿠키함 화면에 변경 사항 전달
    savedCookieMessages.value =
        List<String>.from(savedCookies);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 25,
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: theme.dividerColor,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '콰작! 미션 클리어!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _isComplete
                  ? '행운의 메시지가 도착했어!'
                  : '포춘쿠키를 터치해서 깨뜨려 봐!',
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 15),

            // 이미지 터치 및 전환 애니메이션
            GestureDetector(
              onTap: _breakCookie,
              child: AnimatedSwitcher(
                duration: const Duration(
                  milliseconds: 350,
                ),
                switchInCurve: Curves.elasticOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: RotationTransition(
                      turns: Tween<double>(
                        begin: -0.04,
                        end: 0,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Image.asset(
                  _currentImage,
                  key: ValueKey(_currentImage),
                  width: 270,
                  height: 270,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 터치 안내
            if (!_isComplete)
              Text(
                '톡! 톡! 터치해서 쿠키를 깨뜨려!',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

            // 쿠키 파괴 완료 후 응원 문구
            AnimatedSwitcher(
              duration: const Duration(
                milliseconds: 500,
              ),
              child: _isComplete
                  ? Column(
                      key: const ValueKey('message'),
                      children: [
                        Text(
                          '✦ TODAY\'S FORTUNE ✦',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          _message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.5,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              '고마워! 내일도 콰작!',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox(
                      key: ValueKey('empty'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

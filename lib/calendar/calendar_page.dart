
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../home/task_model.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.tasks,
  });

  // 메인 화면에서 전달받는 과제 목록
  final List<Assignment> tasks;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

// 미저장 기록 확인창 선택 결과
enum LeaveAction {
  save,
  cancel,
}

class _CalendarPageState extends State<CalendarPage> {
  // 앱 디자인 색상
  static const Color bg = Color(0xFFFFF8F5);
  static const Color white = Color(0xFFFFFEFD);
  static const Color brown = Color(0xFF9B6848);
  static const Color dark = Color(0xFF49352D);
  static const Color peach = Color(0xFFFFE9D8);
  static const Color border = Color(0xFFF0E5E0);
  static const Color muted = Color(0xFFAA9690);

  // 기존 기록이 유지되도록 저장 키 유지
  static const String storageKey =
      'kwajak_calendar_records_v1';

  final SharedPreferencesAsync prefs =
      SharedPreferencesAsync();

  final TextEditingController memoController =
      TextEditingController();

  late DateTime currentMonth;
  late DateTime selectedDate;

  bool isLoading = true;
  bool isSaving = false;

  // 날짜별 기분 및 메모
  Map<String, String> savedMoods = {};
  Map<String, String> savedMemos = {};

  String? selectedMood;

  final List<String> weekdays = [
    '일', '월', '화', '수', '목', '금', '토',
  ];

  // 토끼 마스코트 이미지
  final Map<String, String> moodImages = {
    '신남': 'assets/images/moods/01_신남.png',
    '행복': 'assets/images/moods/02_행복.png',
    '보통': 'assets/images/moods/03_보통.png',
    '피곤': 'assets/images/moods/04_피곤.png',
    '슬픔': 'assets/images/moods/05_슬픔.png',
  };

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    currentMonth = DateTime(now.year, now.month);
    selectedDate = DateTime(
      now.year,
      now.month,
      now.day,
    );

    _loadRecords();
  }

  @override
  void dispose() {
    memoController.dispose();
    super.dispose();
  }

  // 날짜를 문자열 키로 변환
  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  // 기분 및 메모 불러오기
  Future<void> _loadRecords() async {
    try {
      final raw = await prefs.getString(storageKey);

      if (raw != null) {
        final data =
            jsonDecode(raw) as Map<String, dynamic>;

        savedMoods = Map<String, String>.from(
          data['moods'] ?? {},
        );

        savedMemos = Map<String, String>.from(
          data['memos'] ?? {},
        );
      }
    } catch (error) {
      debugPrint('캘린더 기록 불러오기 실패: $error');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
      _loadSelectedDate();
    });
  }

  // 선택한 날짜의 기록 표시
  void _loadSelectedDate() {
    final key = _dateKey(selectedDate);

    selectedMood = savedMoods[key];
    memoController.text = savedMemos[key] ?? '';
  }

  // 저장하지 않은 변경 사항 확인
  bool get _hasUnsavedChanges {
    final key = _dateKey(selectedDate);

    final oldMemo = savedMemos[key] ?? '';
    final newMemo = memoController.text.trim();

    final oldMood = savedMoods[key];

    return oldMemo != newMemo ||
        oldMood != selectedMood;
  }

  // 기분 및 메모 저장
  Future<bool> _saveRecords({
    bool showMessage = true,
  }) async {
    if (isSaving || isLoading) return false;

    setState(() {
      isSaving = true;
    });

    final key = _dateKey(selectedDate);

    final newMoods =
        Map<String, String>.from(savedMoods);

    final newMemos =
        Map<String, String>.from(savedMemos);

    final memo = memoController.text.trim();

    if (memo.isEmpty) {
      newMemos.remove(key);
    } else {
      newMemos[key] = memo;
    }

    if (selectedMood == null) {
      newMoods.remove(key);
    } else {
      newMoods[key] = selectedMood!;
    }

    final json = jsonEncode({
      'moods': newMoods,
      'memos': newMemos,
    });

    try {
      await prefs.setString(storageKey, json);

      if (!mounted) return false;

      setState(() {
        savedMoods = newMoods;
        savedMemos = newMemos;
        isSaving = false;
      });

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('기분과 메모가 저장되었어요!'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      return true;
    } catch (error) {
      if (!mounted) return false;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('저장에 실패했어요: $error'),
        ),
      );

      return false;
    }
  }

  // 미저장 기록 확인 팝업
  Future<bool> _confirmLeave() async {
    if (!_hasUnsavedChanges) {
      return true;
    }

    final action = await showDialog<LeaveAction>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          title: const Text(
            '저장하지 않은 기록이 있어요',
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),

          content: const Text(
            '작성 중인 메모나 선택한 기분이 있어요.\n'
            '어떻게 할까요?',
            style: TextStyle(
              color: dark,
              fontSize: 15,
              height: 1.5,
            ),
          ),

          actionsPadding:
              const EdgeInsets.fromLTRB(20, 0, 20, 20),

          actions: [
            Row(
              children: [
                // 취소 버튼
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(
                        dialogContext,
                        LeaveAction.cancel,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: peach,
                      foregroundColor: brown,
                      elevation: 0,
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text(
                      '취소',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // 저장 후 이동 버튼
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(
                        dialogContext,
                        LeaveAction.save,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brown,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text(
                      '저장 후 이동',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (!mounted) return false;

    if (action == null ||
        action == LeaveAction.cancel) {
      return false;
    }

    return await _saveRecords(
      showMessage: false,
    );
  }

  // 날짜 선택
  Future<void> _selectDate(DateTime date) async {
    if (DateUtils.isSameDay(selectedDate, date)) {
      return;
    }

    final canLeave = await _confirmLeave();

    if (!canLeave || !mounted) return;

    setState(() {
      selectedDate = date;
      _loadSelectedDate();
    });
  }

  // 이전 달 / 다음 달 이동
  Future<void> _changeMonth(int amount) async {
    final canLeave = await _confirmLeave();

    if (!canLeave || !mounted) return;

    setState(() {
      currentMonth = DateTime(
        currentMonth.year,
        currentMonth.month + amount,
      );

      selectedDate = DateTime(
        currentMonth.year,
        currentMonth.month,
        1,
      );

      _loadSelectedDate();
    });
  }

  // 기분 선택
  void _selectMood(String mood) {
    setState(() {
      selectedMood = mood;
    });
  }

  // 기분 선택 취소
  void _clearMood() {
    setState(() {
      selectedMood = null;
    });
  }

  // 메인 화면에 등록된 과제 가져오기
  List<Assignment> _getTasksForDay(DateTime date) {
    return widget.tasks.where((task) {
      return DateUtils.isSameDay(
        task.deadline,
        date,
      );
    }).toList();
  }

  // 과제 중요도 색상
  Color _priorityColor(String priority) {
    switch (priority) {
      case '높음':
        return const Color(0xFFC4514B);
      case '보통':
        return const Color(0xFFA47724);
      case '낮음':
        return const Color(0xFF527B49);
      default:
        return brown;
    }
  }

  // 토끼 표정 이미지
  Widget _moodImage(
    String mood, {
    double size = 36,
  }) {
    final path = moodImages[mood];

    if (path == null) {
      return Icon(
        Icons.sentiment_satisfied_alt,
        color: brown,
        size: size,
      );
    }

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.sentiment_satisfied_alt,
          color: brown,
          size: size * 0.7,
        );
      },
    );
  }

  // 카드 디자인
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    );
  }

  // 월 이동 헤더
  Widget _monthHeader() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: peach,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: brown,
            ),
          ),

          Text(
            '${currentMonth.year}년 '
            '${currentMonth.month}월',
            style: const TextStyle(
              color: dark,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          IconButton(
            onPressed: () => _changeMonth(1),
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: brown,
            ),
          ),
        ],
      ),
    );
  }

  // 요일 표시
  Widget _weekdayHeader() {
    return SizedBox(
      height: 25,
      child: Row(
        children: List.generate(7, (index) {
          return Expanded(
            child: Center(
              child: Text(
                weekdays[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: index == 0
                      ? Colors.red.shade600
                      : index == 6
                          ? Colors.blue.shade700
                          : dark,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // 달력 날짜 칸
  Widget _dayGrid({
    required int rowCount,
    required int startWeekday,
    required int daysInMonth,
    required double cellHeight,
    required bool shrinkWrap,
  }) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: shrinkWrap,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rowCount * 7,
      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
        mainAxisExtent: cellHeight,
      ),
      itemBuilder: (context, index) {
        final day = index - startWeekday + 1;

        if (day < 1 || day > daysInMonth) {
          return const SizedBox.shrink();
        }

        final date = DateTime(
          currentMonth.year,
          currentMonth.month,
          day,
        );

        final key = _dateKey(date);

        final isSelected = DateUtils.isSameDay(
          selectedDate,
          date,
        );

        final isToday = DateUtils.isSameDay(
          DateTime.now(),
          date,
        );

        final tasks = _getTasksForDay(date);
        final mood = savedMoods[key];

        final hasMemo =
            (savedMemos[key] ?? '').trim().isNotEmpty;

        final weekday = index % 7;

        return InkWell(
          onTap: () => _selectDate(date),
          borderRadius: BorderRadius.circular(11),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? peach : bg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: isSelected
                    ? brown
                    : isToday
                        ? const Color(0xFFD5AC8F)
                        : border,
                width: isSelected ? 2 : 1,
              ),
            ),

            // 날짜 숫자만 왼쪽 위로!
            child: LayoutBuilder(
              builder: (context, constraints) {
                final small = cellHeight < 63;

                final dateFontSize = small ? 12.0 : 15.0;
                final topPadding = small ? 5.0 : 8.0;
                final leftPadding = small ? 6.0 : 10.0;

                // 좁은 날짜 칸에서도 이미지가 넘치지 않도록
                final moodSize = small ? 27.0 : 47.0;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. 날짜 숫자 - 왼쪽 위
                    Positioned(
                      top: topPadding,
                      left: leftPadding,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: dateFontSize,
                          fontWeight:
                              isSelected || isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                          color: weekday == 0
                              ? Colors.red.shade600
                              : weekday == 6
                                  ? Colors.blue.shade700
                                  : dark,
                        ),
                      ),
                    ),

                    // 2. 토끼와 기록 표시 - 가운데
                    Positioned.fill(
                      top: small ? 14 : 22,
                      bottom: 2,
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (mood != null)
                            Flexible(
                              child: _moodImage(
                                mood,
                                size: moodSize,
                              ),
                            ),

                          // 메모 작성 날짜 표시
                          if (hasMemo)
                            const Icon(
                              Icons.sticky_note_2_outlined,
                              size: 12,
                              color: brown,
                            ),

                          // 과제가 있는 날짜에 점 표시
                          if (tasks.isNotEmpty)
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children:
                                  tasks.take(3).map((task) {
                                return Container(
                                  width: 4,
                                  height: 4,
                                  margin:
                                      const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _priorityColor(
                                      task.priority,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  // 달력 아래 표시 설명
  Widget _calendarLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircleAvatar(
          radius: 3,
          backgroundColor: brown,
        ),
        const SizedBox(width: 5),
        const Text(
          '과제',
          style: TextStyle(
            fontSize: 11,
            color: muted,
          ),
        ),
        const SizedBox(width: 12),
        _moodImage('행복', size: 18),
        const SizedBox(width: 4),
        const Text(
          '기분',
          style: TextStyle(
            fontSize: 11,
            color: muted,
          ),
        ),
        const SizedBox(width: 12),
        const Icon(
          Icons.sticky_note_2_outlined,
          size: 14,
          color: brown,
        ),
        const SizedBox(width: 4),
        const Text(
          '메모',
          style: TextStyle(
            fontSize: 11,
            color: muted,
          ),
        ),
      ],
    );
  }

  // 왼쪽 달력
  Widget _buildCalendar({
    required bool fillHeight,
  }) {
    final firstDay = DateTime(
      currentMonth.year,
      currentMonth.month,
      1,
    );

    final daysInMonth = DateUtils.getDaysInMonth(
      currentMonth.year,
      currentMonth.month,
    );

    final startWeekday = firstDay.weekday % 7;

    final rowCount =
        (startWeekday + daysInMonth + 6) ~/ 7;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        mainAxisSize: fillHeight
            ? MainAxisSize.max
            : MainAxisSize.min,
        children: [
          _monthHeader(),
          const SizedBox(height: 12),
          _weekdayHeader(),
          const SizedBox(height: 8),

          if (fillHeight)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 5.0;

                  final height = constraints.maxHeight;

                  final cellHeight =
                      (height -
                          spacing * (rowCount - 1)) /
                          rowCount;

                  return _dayGrid(
                    rowCount: rowCount,
                    startWeekday: startWeekday,
                    daysInMonth: daysInMonth,
                    cellHeight: cellHeight,
                    shrinkWrap: false,
                  );
                },
              ),
            )
          else
            _dayGrid(
              rowCount: rowCount,
              startWeekday: startWeekday,
              daysInMonth: daysInMonth,
              cellHeight: 64,
              shrinkWrap: true,
            ),

          const SizedBox(height: 10),
          _calendarLegend(),
        ],
      ),
    );
  }

  // 과제 카드 - 조회 전용
  Widget _taskItem(Assignment task) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            task.completed
                ? Icons.check_circle
                : Icons.book_outlined,
            color: brown,
            size: 21,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: dark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: task.completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${task.subject} · '
                  '중요도 ${task.priority}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),

                if (task.memo.trim().isNotEmpty)
                  Text(
                    task.memo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),

          if (task.completed)
            const Text(
              '완료',
              style: TextStyle(
                color: brown,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }

  // 오른쪽 위 - 날짜별 과제
  Widget _buildTaskPanel({
    required bool fillHeight,
  }) {
    final tasks = _getTasksForDay(selectedDate);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        mainAxisSize: fillHeight
            ? MainAxisSize.max
            : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_outlined,
                color: brown,
                size: 23,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${selectedDate.month}월 '
                  '${selectedDate.day}일의 과제',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${tasks.length}개',
                style: const TextStyle(
                  color: brown,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (tasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 20,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  '등록된 과제가 없어요.',
                ),
              ),
            )
          else if (fillHeight)
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  return _taskItem(tasks[index]);
                },
              ),
            )
          else
            ...tasks.map(_taskItem),
        ],
      ),
    );
  }

  // 토끼 기분 선택 메뉴
  Widget _buildMoodSelector() {
    return PopupMenuButton<String>(
      tooltip: '기분 선택',
      onSelected: _selectMood,
      itemBuilder: (context) {
        return moodImages.keys.map((mood) {
          return PopupMenuItem<String>(
            value: mood,
            child: Row(
              children: [
                _moodImage(mood, size: 42),
                const SizedBox(width: 10),
                Text(
                  mood,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: peach,
          borderRadius: BorderRadius.circular(23),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selectedMood == null)
              const Icon(
                Icons.sentiment_satisfied_alt_outlined,
                color: brown,
              )
            else
              _moodImage(
                selectedMood!,
                size: 29,
              ),

            const SizedBox(width: 7),

            Text(
              selectedMood ?? '기분 선택',
              style: const TextStyle(
                color: dark,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Icon(
              Icons.keyboard_arrow_down,
              color: brown,
            ),
          ],
        ),
      ),
    );
  }

  // 메모 입력창
  Widget _memoTextField() {
    return TextField(
      controller: memoController,
      expands: true,
      minLines: null,
      maxLines: null,
      maxLength: 200,
      textAlignVertical: TextAlignVertical.top,
      decoration: InputDecoration(
        hintText:
            '오늘 있었던 일이나 느낀 점을 기록해 보세요!',
        hintStyle: const TextStyle(
          color: muted,
          fontSize: 12,
        ),
        filled: true,
        fillColor: bg,
        contentPadding: const EdgeInsets.all(12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: brown),
        ),
      ),
    );
  }

  // 오른쪽 아래 - 날짜별 메모
  Widget _buildMemoPanel({
    required bool fillHeight,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        mainAxisSize: fillHeight
            ? MainAxisSize.max
            : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note,
                color: brown,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${selectedDate.month}월 '
                  '${selectedDate.day}일 메모',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Text(
                '기분',
                style: TextStyle(
                  color: dark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              _buildMoodSelector(),
              if (selectedMood != null)
                IconButton(
                  onPressed: _clearMood,
                  tooltip: '기분 선택 취소',
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: muted,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          if (fillHeight)
            Expanded(child: _memoTextField())
          else
            SizedBox(
              height: 140,
              child: _memoTextField(),
            ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: isLoading || isSaving
                  ? null
                  : () => _saveRecords(),
              icon: const Icon(
                Icons.check,
                size: 17,
              ),
              label: Text(
                isSaving ? '저장 중...' : '저장',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 화면 상단 제목
  Widget _pageHeader() {
    return const Row(
      children: [
        Icon(
          Icons.calendar_month_rounded,
          color: brown,
          size: 28,
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                '과제 캘린더',
                style: TextStyle(
                  color: dark,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 3),
              Text(
                '과제 일정과 오늘의 기록을 '
                '한눈에 확인해 보세요.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 전체 캘린더 화면
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: brown,
            ),
          );
        }

        final desktop =
            constraints.maxWidth >= 900 &&
            constraints.maxHeight >= 660;

        if (desktop) {
          // Edge 가로 화면
          return ColoredBox(
            color: bg,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                18, 12, 18, 10,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1700,
                  ),
                  child: Column(
                    children: [
                      _pageHeader(),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            // 왼쪽 달력
                            Expanded(
                              flex: 11,
                              child: _buildCalendar(
                                fillHeight: true,
                              ),
                            ),

                            const SizedBox(width: 16),

                            // 오른쪽 과제와 메모
                            Expanded(
                              flex: 9,
                              child: Column(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: _buildTaskPanel(
                                      fillHeight: true,
                                    ),
                                  ),

                                  const SizedBox(height: 14),

                                  Expanded(
                                    flex: 6,
                                    child: _buildMemoPanel(
                                      fillHeight: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // 모바일 및 좁은 화면
        return ColoredBox(
          color: bg,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _pageHeader(),
                const SizedBox(height: 16),
                _buildCalendar(fillHeight: false),
                const SizedBox(height: 14),
                _buildTaskPanel(fillHeight: false),
                const SizedBox(height: 14),
                _buildMemoPanel(fillHeight: false),
              ],
            ),
          ),
        );
      },
    );
  }
}

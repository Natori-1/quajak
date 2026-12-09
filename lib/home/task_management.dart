
import 'package:flutter/material.dart';
import 'task_model.dart';
import 'task_card.dart';

// 콰작! 라이트 모드 색상
const Color taskCard = Color(0xFFFFFEFD);
const Color taskBrown = Color(0xFF9B6848);
const Color taskText = Color(0xFF49352D);
const Color taskMuted = Color(0xFFAA9690);
const Color taskLine = Color(0xFFF0E5E0);
const Color taskCoral = Color(0xFFE9857D);

class TaskManagement extends StatelessWidget {
  const TaskManagement({
    super.key,
    required this.tasks,
    required this.filter,
    required this.onFilterChanged,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onCompletionChanged,
  });

  final List<Assignment> tasks;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onAdd;
  final ValueChanged<Assignment> onEdit;
  final ValueChanged<Assignment> onDelete;
  final void Function(Assignment, bool) onCompletionChanged;

  int get _completedCount =>
      tasks.where((task) => task.completed).length;

  double get _progress =>
      tasks.isEmpty ? 0 : _completedCount / tasks.length;

  // 오늘 날짜 기준 과제
  List<Assignment> get _todayTasks {
    final now = DateTime.now();

    return tasks.where((task) {
      return task.deadline.year == now.year &&
          task.deadline.month == now.month &&
          task.deadline.day == now.day;
    }).toList();
  }

  // 오늘 완료된 과제
  int get _todayCompletedCount =>
      _todayTasks.where((task) => task.completed).length;

  // 오늘 과제 진행률
  double get _todayProgress =>
      _todayTasks.isEmpty
          ? 0
          : _todayCompletedCount / _todayTasks.length;

  // 필터링 및 정렬
  List<Assignment> get _filteredTasks {
    final now = DateTime.now();

    final result = tasks.where((task) {
      switch (filter) {
        case '중요':
          return task.priority == '높음';

        case '오늘':
          return task.deadline.year == now.year &&
              task.deadline.month == now.month &&
              task.deadline.day == now.day;

        case '이번 주':
          final today = DateTime(now.year, now.month, now.day);
          final lastDay = today.add(
            Duration(days: 7 - now.weekday),
          );

          final deadline = DateTime(
            task.deadline.year,
            task.deadline.month,
            task.deadline.day,
          );

          return !deadline.isBefore(today) &&
              !deadline.isAfter(lastDay);

        default:
          return true;
      }
    }).toList();

    int priorityOrder(String priority) {
      switch (priority) {
        case '높음':
          return 0;
        case '보통':
          return 1;
        default:
          return 2;
      }
    }

    result.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }

      final compare = priorityOrder(a.priority)
          .compareTo(priorityOrder(b.priority));

      if (compare != 0) return compare;

      return a.deadline.compareTo(b.deadline);
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final visibleTasks = _filteredTasks;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        isDark ? const Color(0xFFB9AAA1) : taskMuted;
    final cardColor = theme.colorScheme.surface;
    final primaryColor = theme.colorScheme.primary;
    final lineColor = isDark
        ? const Color(0xFF51443D)
        : taskLine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGreeting(
          context,
          textColor,
          mutedColor,
          isDark,
        ),

        _buildProgressCard(
          textColor,
          mutedColor,
          cardColor,
          primaryColor,
          lineColor,
        ),

        _buildFilter(
          cardColor,
          primaryColor,
          mutedColor,
          lineColor,
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(22, 15, 22, 9),
          child: Row(
            children: [
              Text(
                '나의 과제',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '${visibleTasks.length}개',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: visibleTasks.isEmpty
              ? _buildEmptyState(
                  textColor,
                  mutedColor,
                  primaryColor,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    18, 0, 18, 18,
                  ),
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];

                    return TaskCard(
                      task: task,
                      onEdit: () => onEdit(task),
                      onDelete: () =>
                          _confirmDelete(context, task),
                      onCompletionChanged: (value) =>
                          onCompletionChanged(task, value),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // 인사말 영역
  Widget _buildGreeting(
    BuildContext context,
    Color textColor,
    Color mutedColor,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 23, 22, 15),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '안녕하세요! ✨',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '오늘도\n콰작! 해봐요 ',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 25,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF49372F)
                  : const Color(0xFFFFE9D8),
              borderRadius: BorderRadius.circular(25),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Image.asset(
                'assets/images/kwajak_character.png',
                width: 76,
                height: 76,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 과제 진행률 카드
  Widget _buildProgressCard(
    Color textColor,
    Color mutedColor,
    Color cardColor,
    Color primaryColor,
    Color lineColor,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(18, 3, 18, 14),
      child: Column(
        children: [
          // 오늘의 과제
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(23),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오늘의 과제',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '$_todayCompletedCount / ${_todayTasks.length}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(_todayProgress * 100).round()}% 완료',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: _todayProgress,
                    minHeight: 9,
                    backgroundColor: lineColor,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  '오늘 마감되는 과제 기준',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 전체 과제
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      '전체 과제',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      '$_completedCount / ${tasks.length}',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 12,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      '${(_progress * 100).round()}% 완료',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 6,
                    backgroundColor: lineColor,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 과제 필터 버튼
  Widget _buildFilter(
    Color cardColor,
    Color primaryColor,
    Color mutedColor,
    Color lineColor,
  ) {
    const filters = ['전체', '중요', '오늘', '이번 주'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: filters.map((value) {
          final selected = filter == value;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => onFilterChanged(value),
                child: Container(
                  height: 43,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? primaryColor
                        : cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? primaryColor
                          : lineColor,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : mutedColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // 과제가 없을 때
  Widget _buildEmptyState(
    Color textColor,
    Color mutedColor,
    Color primaryColor,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_turned_in_outlined,
            color: mutedColor,
            size: 46,
          ),
          const SizedBox(height: 12),
          Text(
            '표시할 과제가 없어요.',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '새 과제를 추가하고 하나씩 완료해 보세요!',
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 17),
            label: const Text('과제 추가'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: BorderSide(color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  // 과제 삭제 확인
  Future<void> _confirmDelete(
    BuildContext context,
    Assignment task,
  ) async {
    final theme = Theme.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        title: Text(
          '과제를 삭제할까요?',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
          ),
        ),
        content: Text(
          '"${task.title}" 과제가 목록에서 삭제됩니다.',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              '삭제',
              style: TextStyle(color: taskCoral),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      onDelete(task);
    }
  }
}

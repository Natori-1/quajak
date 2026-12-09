
import 'package:flutter/material.dart';
import '../common/app_theme.dart';
import 'task_model.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onCompletionChanged,
  });

  final Assignment task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onCompletionChanged;

  // 중요도별 글자 색상
  Color _priorityColor(String priority, bool isDark) {
    switch (priority) {
      case '높음':
        return isDark
            ? const Color(0xFFFF9B91)
            : const Color(0xFFC4514B);
      case '보통':
        return isDark
            ? const Color(0xFFFFD080)
            : const Color(0xFFA47724);
      case '낮음':
        return isDark
            ? const Color(0xFFB9D99F)
            : const Color(0xFF527B49);
      default:
        return isDark
            ? AppColors.darkBrown
            : AppColors.brown;
    }
  }

  // 중요도별 배경 색상
  Color _priorityBackground(String priority, bool isDark) {
    switch (priority) {
      case '높음':
        return isDark
            ? const Color(0xFF553431)
            : const Color(0xFFFBE2DF);
      case '보통':
        return isDark
            ? const Color(0xFF51432C)
            : const Color(0xFFFFF0CC);
      case '낮음':
        return isDark
            ? const Color(0xFF354532)
            : const Color(0xFFE4F0DF);
      default:
        return isDark
            ? const Color(0xFF49372F)
            : const Color(0xFFF5EDE7);
    }
  }

  // 과목별 글자 색상
  Color _subjectColor(String subject, bool isDark) {
    switch (subject) {
      case '전공':
        return isDark
            ? const Color(0xFFD7B4ED)
            : const Color(0xFF8B6B9C);
      case '교양':
        return isDark
            ? const Color(0xFFAED6E8)
            : const Color(0xFF6B91A5);
      default:
        return isDark
            ? AppColors.darkBrown
            : AppColors.brown;
    }
  }

  // 과목별 배경 색상
  Color _subjectBackground(String subject, bool isDark) {
    switch (subject) {
      case '전공':
        return isDark
            ? const Color(0xFF49384F)
            : const Color(0xFFF0E8F5);
      case '교양':
        return isDark
            ? const Color(0xFF344650)
            : const Color(0xFFE7F0F5);
      default:
        return isDark
            ? const Color(0xFF49372F)
            : const Color(0xFFF5EDE7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final priorityColor =
        _priorityColor(task.priority, isDark);

    final priorityBackground =
        _priorityBackground(task.priority, isDark);

    final subjectColor =
        _subjectColor(task.subject, isDark);

    final subjectBackground =
        _subjectBackground(task.subject, isDark);

    final cardColor = theme.colorScheme.surface;
    final textColor = theme.colorScheme.onSurface;

    final mutedColor = isDark
        ? AppColors.darkGray
        : AppColors.gray;

    final borderColor = isDark
        ? const Color(0xFF51443D)
        : AppColors.cream;

    final primaryColor = theme.colorScheme.primary;

    final deleteColor = isDark
        ? const Color(0xFFFF9B91)
        : const Color(0xFFE9857D);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          // 과제 완료 체크
          Checkbox(
            value: task.completed,
            activeColor: primaryColor,
            checkColor: isDark
                ? AppColors.darkBackground
                : Colors.white,
            side: BorderSide(
              color: mutedColor,
              width: 1.8,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            onChanged: (value) {
              onCompletionChanged(value ?? false);
            },
          ),

          // 과제 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 과제명
                Text(
                  task.title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    decoration: task.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: mutedColor,
                  ),
                ),

                const SizedBox(height: 8),

                // 과목 / 중요도 / 마감일
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // 과목
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: subjectBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.subject,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: subjectColor,
                        ),
                      ),
                    ),

                    // 중요도
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: priorityBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.priority,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: priorityColor,
                        ),
                      ),
                    ),

                    // 마감 날짜 및 시간
                    Text(
                      '${task.deadline.month}월 '
                      '${task.deadline.day}일 '
                      '${task.deadline.hour >= 12 ? '오후' : '오전'} '
                      '${(task.deadline.hour % 12 == 0 ? 12 : task.deadline.hour % 12).toString().padLeft(2, '0')}:'
                      '${task.deadline.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 수정 버튼
          IconButton(
            onPressed: onEdit,
            icon: Icon(
              Icons.edit_outlined,
              size: 19,
              color: primaryColor,
            ),
          ),

          // 삭제 버튼
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline,
              size: 19,
              color: deleteColor,
            ),
          ),
        ],
      ),
    );
  }
}

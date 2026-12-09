
import 'package:flutter/material.dart';
import 'task_model.dart';

class TaskForm extends StatefulWidget {
  final Assignment? task;

  const TaskForm({
    super.key,
    this.task,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _titleController = TextEditingController();
  final _memoController = TextEditingController();

  String _subject = '전공';
  String _priority = '보통';
  String _estimatedTime = '1시간';

  DateTime _deadline = DateTime.now();
  TimeOfDay _deadlineTime = const TimeOfDay(
    hour: 23,
    minute: 59,
  );

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    if (task != null) {
      _titleController.text = task.title;
      _memoController.text = task.memo;
      _subject = task.subject;
      _priority = task.priority;
      _estimatedTime = task.estimatedTime;

      _deadline = task.deadline;

      _deadlineTime = TimeOfDay(
        hour: task.deadline.hour,
        minute: task.deadline.minute,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  // 날짜 선택
  Future<void> _selectDeadline() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selected != null) {
      setState(() {
        _deadline = DateTime(
          selected.year,
          selected.month,
          selected.day,
          _deadlineTime.hour,
          _deadlineTime.minute,
        );
      });
    }
  }

  // 시간 선택
  Future<void> _selectDeadlineTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _deadlineTime,
    );

    if (selected != null) {
      setState(() {
        _deadlineTime = selected;

        _deadline = DateTime(
          _deadline.year,
          _deadline.month,
          _deadline.day,
          selected.hour,
          selected.minute,
        );
      });
    }
  }

  // 과제 저장
  Future<void> _saveTask() async {
    if (_titleController.text.trim().isEmpty) {
      await showDialog(
        context: context,
        useRootNavigator: true,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);

          return AlertDialog(
            backgroundColor: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              '과제명 입력 안내',
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              '과제명을 입력해 주세요.',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(
                    dialogContext,
                    rootNavigator: true,
                  ).pop();
                },
                child: Text(
                  '확인',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );

      return;
    }

    // 날짜와 시간을 하나로 결합
    final finalDeadline = DateTime(
      _deadline.year,
      _deadline.month,
      _deadline.day,
      _deadlineTime.hour,
      _deadlineTime.minute,
    );

    final result = Assignment(
      title: _titleController.text.trim(),
      subject: _subject,
      deadline: finalDeadline,
      priority: _priority,
      estimatedTime: _estimatedTime,
      memo: _memoController.text.trim(),
      completed: widget.task?.completed ?? false,

      // 수정 시 기존 알림 ID 유지
      notificationId: widget.task?.notificationId,
    );

    Navigator.pop(context, result);
  }

  // 섹션 제목
  Widget _sectionTitle(String title) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 입력창
  Widget _inputField({
    required TextEditingController controller,
    String hint = '',
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(
        color: theme.colorScheme.onSurface,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 13,
        ),
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.all(15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: theme.dividerColor,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: theme.dividerColor,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // 일반 선택 버튼
  Widget _choiceButtons({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: 8,
      children: options.map((value) {
        final isSelected = selected == value;

        return ChoiceChip(
          label: Text(value),
          selected: isSelected,
          onSelected: (_) => onChanged(value),
          selectedColor: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          side: BorderSide(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.dividerColor,
          ),
          showCheckmark: false,
          labelStyle: TextStyle(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : isDark
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }

  // 중요도 선택 버튼
  Widget _priorityButtons() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final colors = {
      '높음': isDark
          ? const Color(0xFFFF8F87)
          : const Color(0xFFC4514B),
      '보통': isDark
          ? const Color(0xFFFFC66D)
          : const Color(0xFFA47724),
      '낮음': isDark
          ? const Color(0xFF9ACB8D)
          : const Color(0xFF527B49),
    };

    final backgrounds = {
      '높음': isDark
          ? const Color(0xFF563633)
          : const Color(0xFFFBE2DF),
      '보통': isDark
          ? const Color(0xFF51432E)
          : const Color(0xFFFFF0CC),
      '낮음': isDark
          ? const Color(0xFF354A32)
          : const Color(0xFFE4F0DF),
    };

    return Wrap(
      spacing: 8,
      children: ['높음', '보통', '낮음'].map((value) {
        final selected = _priority == value;
        final color = colors[value]!;

        return ChoiceChip(
          label: Text(value),
          selected: selected,
          onSelected: (_) {
            setState(() => _priority = value);
          },
          selectedColor: backgrounds[value]!,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          side: BorderSide(
            color: selected ? color : theme.dividerColor,
          ),
          showCheckmark: false,
          labelStyle: TextStyle(
            color: selected
                ? color
                : theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }

  // 날짜 및 시간 선택 UI
  Widget _deadlinePicker({
    required VoidCallback onTap,
    required IconData icon,
    required String value,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: theme.dividerColor,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Text(
              value,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.keyboard_arrow_down,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                isEditing ? '과제 수정하기 ✏️' : '새 과제 추가하기 ✨',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 23),

              _sectionTitle('과제명'),

              _inputField(
                controller: _titleController,
                hint: '과제명을 입력해 주세요.',
              ),

              const SizedBox(height: 20),

              _sectionTitle('과제 종류'),

              _choiceButtons(
                options: const ['전공', '교양'],
                selected: _subject,
                onChanged: (value) {
                  setState(() => _subject = value);
                },
              ),

              const SizedBox(height: 20),

              _sectionTitle('중요도'),

              _priorityButtons(),

              const SizedBox(height: 20),

              _sectionTitle('마감일'),

              _deadlinePicker(
                onTap: _selectDeadline,
                icon: Icons.calendar_today_outlined,
                value: '${_deadline.year}년 '
                    '${_deadline.month}월 '
                    '${_deadline.day}일',
              ),

              const SizedBox(height: 15),

              _sectionTitle('마감 시간'),

              _deadlinePicker(
                onTap: _selectDeadlineTime,
                icon: Icons.access_time,
                value: _deadlineTime.format(context),
              ),

              const SizedBox(height: 20),

              _sectionTitle('예상 소요 시간'),

              _choiceButtons(
                options: const [
                  '30분',
                  '1시간',
                  '2시간',
                  '3시간 이상',
                ],
                selected: _estimatedTime,
                onChanged: (value) {
                  setState(() => _estimatedTime = value);
                },
              ),

              const SizedBox(height: 20),

              _sectionTitle('메모 (선택사항)'),

              _inputField(
                controller: _memoController,
                hint: '추가로 기록할 내용이 있나요?',
                maxLines: 3,
              ),

              const SizedBox(height: 27),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    isEditing ? '수정 완료' : '과제 등록하기',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

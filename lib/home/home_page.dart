
import 'package:flutter/material.dart';

import '../cookie/cookie_page.dart';
import '../notification/notification_service.dart';

import 'task_management.dart';
import 'task_model.dart';
import 'task_form.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.tasks,
    required this.onTasksChanged,
  });

  final List<Assignment> tasks;
  final VoidCallback onTasksChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _filter = '전체';

  // 과제 추가 및 수정
  Future<void> _openTaskForm({Assignment? task}) async {
    final result = await showModalBottomSheet<Assignment>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskForm(task: task),
    );

    if (!mounted || result == null) return;

    if (task != null) {
      await NotificationService.cancelTask(task);
    }

    setState(() {
      if (task == null) {
        widget.tasks.add(result);
      } else {
        final index = widget.tasks.indexOf(task);

        if (index >= 0) {
          widget.tasks[index] = result;
        }
      }
    });

    await NotificationService.scheduleTask(result);

    widget.onTasksChanged();
  }

  // 과제 삭제
  Future<void> _deleteTask(Assignment task) async {
    await NotificationService.cancelTask(task);

    if (!mounted) return;

    setState(() {
      widget.tasks.remove(task);
    });

    widget.onTasksChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('과제를 삭제했습니다.'),
      ),
    );
  }

  // 과제 완료 상태 변경
  Future<void> _toggleTask(
    Assignment task,
    bool completed,
  ) async {
    final now = DateTime.now();

    final todayTasks = widget.tasks.where((item) {
      return item.deadline.year == now.year &&
          item.deadline.month == now.month &&
          item.deadline.day == now.day;
    }).toList();

    final wasTodayCompleted =
        todayTasks.isNotEmpty &&
        todayTasks.every((item) => item.completed);

    setState(() {
      task.completed = completed;
    });

    if (completed) {
      await NotificationService.cancelTask(task);
    } else {
      await NotificationService.scheduleTask(task);
    }

    if (!mounted) return;

    widget.onTasksChanged();

    final updatedTodayTasks = widget.tasks.where((item) {
      return item.deadline.year == now.year &&
          item.deadline.month == now.month &&
          item.deadline.day == now.day;
    }).toList();

    final isTodayCompleted =
        updatedTodayTasks.isNotEmpty &&
        updatedTodayTasks.every((item) => item.completed);

    if (!wasTodayCompleted && isTodayCompleted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return const FortuneCookieDialog();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: TaskManagement(
          tasks: widget.tasks,
          filter: _filter,

          onFilterChanged: (value) {
            setState(() {
              _filter = value;
            });
          },

          onAdd: () => _openTaskForm(),

          onEdit: (task) {
            _openTaskForm(task: task);
          },

          onDelete: _deleteTask,

          onCompletionChanged: _toggleTask,
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: isDark ? 3 : 5,
        onPressed: () => _openTaskForm(),
        child: const Icon(
          Icons.add,
          size: 28,
        ),
      ),
    );
  }
}

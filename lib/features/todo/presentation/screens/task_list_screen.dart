import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/todo_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_tasks.dart';
import '../widgets/add_task_bottom_sheet.dart';

enum TaskFilter { all, pending, completed }

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  TaskFilter _currentFilter = TaskFilter.all;

  void _showAddTaskSheet() {
    AddTaskBottomSheet.show(
      context,
      onSave: (title, description) async {
        return await ref.read(todoProvider.notifier).createTodo(
              title,
              description,
            );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final todoState = ref.watch(todoProvider);

    final filteredTodos = switch (_currentFilter) {
      TaskFilter.all => todoState.todos,
      TaskFilter.pending => todoState.pendingTodos,
      TaskFilter.completed => todoState.completedTodos,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          'All Tasks',
          style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  count: todoState.todos.length,
                  isSelected: _currentFilter == TaskFilter.all,
                  onTap: () => setState(() => _currentFilter = TaskFilter.all),
                ),
                const SizedBox(width: AppSpacing.sm),
                _FilterChip(
                  label: 'Pending',
                  count: todoState.pendingTodos.length,
                  isSelected: _currentFilter == TaskFilter.pending,
                  onTap: () =>
                      setState(() => _currentFilter = TaskFilter.pending),
                ),
                const SizedBox(width: AppSpacing.sm),
                _FilterChip(
                  label: 'Done',
                  count: todoState.completedTodos.length,
                  isSelected: _currentFilter == TaskFilter.completed,
                  onTap: () =>
                      setState(() => _currentFilter = TaskFilter.completed),
                ),
              ],
            ),
          ),

          // Tasks list
          Expanded(
            child: todoState.isLoading && todoState.todos.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryYellow,
                    ),
                  )
                : filteredTodos.isEmpty
                    ? EmptyTasks(
                        title: _currentFilter == TaskFilter.completed
                            ? 'No completed tasks'
                            : _currentFilter == TaskFilter.pending
                                ? 'No pending tasks'
                                : 'No tasks yet',
                        subtitle: _currentFilter == TaskFilter.all
                            ? 'Tap + to add your first task'
                            : 'Tasks will appear here',
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(todoProvider.notifier).loadTodos(),
                        color: AppColors.primaryYellow,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: filteredTodos.length,
                          itemBuilder: (context, index) {
                            final todo = filteredTodos[index];
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: TaskCard(
                                todo: todo,
                                onToggle: () {
                                  ref
                                      .read(todoProvider.notifier)
                                      .toggleTodoCompletion(todo.id);
                                },
                                onDelete: () {
                                  ref
                                      .read(todoProvider.notifier)
                                      .deleteTodo(todo.id);
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskSheet,
        backgroundColor: AppColors.primaryYellow,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryYellow : AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '($count)',
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected
                    ? AppColors.white.withValues(alpha: 0.8)
                    : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

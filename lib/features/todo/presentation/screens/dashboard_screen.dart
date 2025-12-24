import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_tasks.dart';
import '../widgets/add_task_bottom_sheet.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  NavItem _currentNavItem = NavItem.home;

  @override
  void initState() {
    super.initState();
    // Load todos when screen loads
    Future.microtask(() {
      ref.read(todoProvider.notifier).loadTodos();
    });
  }

  void _onNavItemSelected(NavItem item) {
    setState(() => _currentNavItem = item);

    switch (item) {
      case NavItem.home:
        // Already on home
        break;
      case NavItem.tasks:
        context.push('/tasks');
        break;
      case NavItem.stats:
        // TODO: Navigate to stats
        break;
      case NavItem.profile:
        _showLogoutDialog();
        break;
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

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
    final authState = ref.watch(authProvider);
    final todoState = ref.watch(todoProvider);
    final userName = authState.user?.name ?? 'User';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Fixed Header
          DashboardHeader(
            userName: userName.split(' ').first,
            streakDays: 7, // TODO: Calculate from actual data
          ),

          // Fixed Progress Card (overlapping header)
          Transform.translate(
            offset: const Offset(0, 20),
            child: ProgressCard(
              completed: todoState.completedCount,
              total: todoState.totalCount,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Today's Tasks Header (fixed)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Tasks",
                  style: AppTextStyles.h3,
                ),
                GestureDetector(
                  onTap: () => context.push('/tasks'),
                  child: Text(
                    'View All',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Tasks List
          Expanded(
            child: todoState.isLoading && todoState.todos.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryYellow,
                    ),
                  )
                : todoState.todos.isEmpty
                    ? const EmptyTasks()
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(todoProvider.notifier).loadTodos(),
                        color: AppColors.primaryYellow,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          itemCount: todoState.todos.length > 5
                              ? 6
                              : todoState.todos.length,
                          itemBuilder: (context, index) {
                            // Show max 5 tasks on dashboard
                            if (index >= 5) {
                              return const SizedBox(height: 80);
                            }

                            final todo = todoState.todos[index];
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
      bottomNavigationBar: AppBottomNav(
        currentItem: _currentNavItem,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}

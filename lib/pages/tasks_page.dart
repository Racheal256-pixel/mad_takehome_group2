import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/task_tile.dart';

typedef AddTaskCallback = void Function(
  String title, {
  String category,
  String priority,
  DateTime? dueDate,
  String notes,
});

typedef UpdateTaskCallback = void Function(
  int index, {
  String? title,
  String? category,
  String? priority,
  DateTime? dueDate,
  bool clearDueDate,
  String? notes,
});

/// Tasks tab — add, search, filter, complete, and delete tasks.
class TasksPage extends StatefulWidget {
  final List<Task> tasks;
  final AddTaskCallback onAddTask;
  final void Function(int index) onToggleTask;
  final void Function(int index)? onDeleteTask;
  final UpdateTaskCallback? onUpdateTask;

  const TasksPage({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onToggleTask,
    this.onDeleteTask,
    this.onUpdateTask,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'General';
  String _selectedPriority = 'Medium';
  DateTime? _selectedDueDate;
  String _draftNotes = '';

  bool _showSearch = false;
  String _searchQuery = '';
  String _filterCategory = 'All';
  String _filterPriority = 'All';
  String _filterStatus = 'All'; // All | Pending | Completed

  void _submitTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    widget.onAddTask(
      title,
      category: _selectedCategory,
      priority: _selectedPriority,
      dueDate: _selectedDueDate,
      notes: _draftNotes,
    );
    setState(() {
      _taskController.clear();
      _selectedDueDate = null;
      _draftNotes = '';
    });
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _selectedDueDate = picked);
  }

  Future<void> _editDraftNotes() async {
    final controller = TextEditingController(text: _draftNotes);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Task Notes'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add details or reminders...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) setState(() => _draftNotes = result.trim());
  }

  void _openTaskDetails(int index) {
    final task = widget.tasks[index];
    final notesController = TextEditingController(text: task.notes);
    String editCategory = task.category;
    String editPriority = task.priority;
    DateTime? editDueDate = task.dueDate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final duePreview =
              Task(title: '', dueDate: editDueDate).formattedDueDate;
          return Padding(
            padding: EdgeInsets.fromLTRB(
                18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _OptionMenuChip(
                      icon: Icons.folder_outlined,
                      label: editCategory,
                      options: Task.categories,
                      onSelected: (v) => setSheet(() => editCategory = v),
                    ),
                    _OptionMenuChip(
                      icon: Icons.flag_outlined,
                      label: editPriority,
                      options: Task.priorities,
                      onSelected: (v) => setSheet(() => editPriority = v),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.event_outlined, size: 16),
                      label: Text(duePreview ?? 'Set due date'),
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: editDueDate ?? now,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 5),
                        );
                        if (picked != null) setSheet(() => editDueDate = picked);
                      },
                    ),
                    if (editDueDate != null)
                      ActionChip(
                        label: const Text('Clear date'),
                        onPressed: () => setSheet(() => editDueDate = null),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Write study notes or details...',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      widget.onUpdateTask?.call(
                        index,
                        category: editCategory,
                        priority: editPriority,
                        dueDate: editDueDate,
                        clearDueDate: editDueDate == null,
                        notes: notesController.text,
                      );
                      Navigator.pop(sheetCtx);
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(notesController.dispose);
  }

  List<int> _filteredTaskIndices() {
    final query = _searchQuery.trim().toLowerCase();
    final indices = <int>[];
    for (int i = 0; i < widget.tasks.length; i++) {
      final task = widget.tasks[i];
      if (_filterCategory != 'All' && task.category != _filterCategory) continue;
      if (_filterPriority != 'All' && task.priority != _filterPriority) continue;
      if (_filterStatus == 'Pending' && task.isCompleted) continue;
      if (_filterStatus == 'Completed' && !task.isCompleted) continue;
      if (query.isNotEmpty &&
          !task.title.toLowerCase().contains(query) &&
          !task.category.toLowerCase().contains(query) &&
          !task.notes.toLowerCase().contains(query)) continue;
      indices.add(i);
    }
    return indices;
  }

  bool get _hasActiveFilter =>
      _filterCategory != 'All' ||
      _filterPriority != 'All' ||
      _filterStatus != 'All';

  void _resetFilters() => setState(() {
        _filterCategory = 'All';
        _filterPriority = 'All';
        _filterStatus = 'All';
      });

  @override
  void dispose() {
    _taskController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalTasks = widget.tasks.length;
    final completedTasks = widget.tasks.where((t) => t.isCompleted).length;
    final visibleIndices = _filteredTaskIndices();
    final draftDueText =
        Task(title: '', dueDate: _selectedDueDate).formattedDueDate;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Add task row ───────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      hintText: 'New task...',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      prefixIcon:
                          Icon(Icons.add_task, size: 18),
                    ),
                    onSubmitted: (_) => _submitTask(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: _submitTask,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Add'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ── Quick options row ──────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _OptionMenuChip(
                  icon: Icons.folder_outlined,
                  label: _selectedCategory,
                  options: Task.categories,
                  onSelected: (v) => setState(() => _selectedCategory = v),
                ),
                const SizedBox(width: 6),
                _OptionMenuChip(
                  icon: Icons.flag_outlined,
                  label: _selectedPriority,
                  options: Task.priorities,
                  onSelected: (v) => setState(() => _selectedPriority = v),
                ),
                const SizedBox(width: 6),
                _SmallPillButton(
                  icon: Icons.event_outlined,
                  label: draftDueText ?? 'Due date',
                  active: _selectedDueDate != null,
                  onTap: _pickDueDate,
                ),
                const SizedBox(width: 6),
                _SmallPillButton(
                  icon: Icons.notes_rounded,
                  label: _draftNotes.isEmpty ? 'Notes' : 'Note added',
                  active: _draftNotes.isNotEmpty,
                  onTap: _editDraftNotes,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Section header with compact search + filter ────────
          Row(
            children: [
              const Expanded(
                child: Text(
                  'My Academic Tasks',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              // Filter button with active indicator
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Filter tasks',
                    icon: const Icon(Icons.tune_rounded,
                        color: AppTheme.primaryDark),
                    onPressed: _showFilterSheet,
                  ),
                  if (_hasActiveFilter)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              // Search toggle — compact icon only
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: _showSearch ? 'Close search' : 'Search tasks',
                icon: Icon(
                  _showSearch ? Icons.close_rounded : Icons.search_rounded,
                  color: AppTheme.primaryDark,
                ),
                onPressed: () {
                  setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchController.clear();
                      _searchQuery = '';
                    }
                  });
                },
              ),
            ],
          ),

          // ── Inline search bar (compact, slides in) ─────────────
          if (_showSearch) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
          ],

          // ── Active filter chips ────────────────────────────────
          if (_hasActiveFilter) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_filterStatus != 'All')
                    _ActiveFilterChip(
                      label: _filterStatus,
                      onRemove: () => setState(() => _filterStatus = 'All'),
                    ),
                  if (_filterCategory != 'All') ...[
                    const SizedBox(width: 6),
                    _ActiveFilterChip(
                      label: _filterCategory,
                      onRemove: () =>
                          setState(() => _filterCategory = 'All'),
                    ),
                  ],
                  if (_filterPriority != 'All') ...[
                    const SizedBox(width: 6),
                    _ActiveFilterChip(
                      label: '${_filterPriority} priority',
                      onRemove: () =>
                          setState(() => _filterPriority = 'All'),
                    ),
                  ],
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _resetFilters,
                    child: const Text(
                      'Clear all',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // ── Stat cards ─────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _compactStatCard(
                  icon: Icons.list_alt_rounded,
                  label: 'Total',
                  count: totalTasks,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _compactStatCard(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Done',
                  count: completedTasks,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _compactStatCard(
                  icon: Icons.pending_outlined,
                  label: 'Pending',
                  count: totalTasks - completedTasks,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Task list ──────────────────────────────────────────
          Expanded(
            child: totalTasks == 0
                ? const _EmptyState()
                : visibleIndices.isEmpty
                    ? const Center(
                        child: Text(
                          'No tasks match your filters.',
                          style:
                              TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: visibleIndices.length,
                        itemBuilder: (ctx, idx) {
                          final taskIndex = visibleIndices[idx];
                          return TaskTile(
                            task: widget.tasks[taskIndex],
                            onToggle: () =>
                                widget.onToggleTask(taskIndex),
                            onDelete: () =>
                                widget.onDeleteTask?.call(taskIndex),
                            onTap: () => _openTaskDetails(taskIndex),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  // ── Filter bottom sheet ──────────────────────────────────────
  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Filter Tasks',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                  ),
                  TextButton(
                    onPressed: () {
                      _resetFilters();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Status',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['All', 'Pending', 'Completed'].map((s) {
                  final selected = _filterStatus == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) =>
                        setSheet(() => setState(() => _filterStatus = s)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Category',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ['All', ...Task.categories].map((c) {
                  final selected = _filterCategory == c;
                  return ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (_) =>
                        setSheet(() => setState(() => _filterCategory = c)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Priority',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['All', ...Task.priorities].map((p) {
                  final selected = _filterPriority == p;
                  return ChoiceChip(
                    label: Text(p),
                    selected: selected,
                    onSelected: (_) =>
                        setSheet(() => setState(() => _filterPriority = p)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compactStatCard({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color),
          ),
          Text(
            label,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 56, color: AppTheme.textSecondary),
          SizedBox(height: 12),
          Text(
            'No tasks available. Add a new task!',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Active filter chip ─────────────────────────────────────────
class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 13, color: AppTheme.primary),
          ),
        ],
      ),
    );
  }
}

// ── Reusable widgets ───────────────────────────────────────────

class _OptionMenuChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> options;
  final ValueChanged<String> onSelected;

  const _OptionMenuChip({
    required this.icon,
    required this.label,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (ctx) => [
        for (final o in options) PopupMenuItem(value: o, child: Text(o)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppTheme.cardSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.primaryDark),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down_rounded,
                size: 16, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _SmallPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SmallPillButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.primarySoft : AppTheme.cardSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: active ? AppTheme.primary : AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: active ? AppTheme.primary : AppTheme.primaryDark),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active
                        ? AppTheme.primary
                        : AppTheme.textPrimary)),
          ],
        ),
      ),
    );
  }
}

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
  final TextEditingController _taskCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _category = 'General';
  String _priority = 'Medium';
  DateTime? _dueDate;
  String _notes = '';

  bool _showSearch = false;
  String _query = '';
  String _filterCategory = 'All';
  String _filterPriority = 'All';
  String _filterStatus = 'All';

  void _submit() {
    final title = _taskCtrl.text.trim();
    if (title.isEmpty) return;
    widget.onAddTask(title,
        category: _category,
        priority: _priority,
        dueDate: _dueDate,
        notes: _notes);
    setState(() {
      _taskCtrl.clear();
      _dueDate = null;
      _notes = '';
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _editNotes() async {
    final ctrl = TextEditingController(text: _notes);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Task Notes'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration:
              const InputDecoration(hintText: 'Add details or reminders...'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null) setState(() => _notes = result.trim());
  }

  void _openDetails(int index) {
    final task = widget.tasks[index];
    final notesCtrl = TextEditingController(text: task.notes);
    String editCat = task.category;
    String editPri = task.priority;
    DateTime? editDue = task.dueDate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final duePreview =
              Task(title: '', dueDate: editDue).formattedDueDate;
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(task.title,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _ChipMenu(
                    icon: Icons.folder_outlined,
                    label: editCat,
                    options: Task.categories,
                    onSelected: (v) => setSheet(() => editCat = v),
                  ),
                  _ChipMenu(
                    icon: Icons.flag_outlined,
                    label: editPri,
                    options: Task.priorities,
                    onSelected: (v) => setSheet(() => editPri = v),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_month_rounded, size: 16),
                    label: Text(duePreview ?? 'Set due date'),
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: editDue ?? now,
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (picked != null) setSheet(() => editDue = picked);
                    },
                  ),
                  if (editDue != null)
                    ActionChip(
                      label: const Text('Clear date'),
                      onPressed: () => setSheet(() => editDue = null),
                    ),
                ]),
                const SizedBox(height: 14),
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Write study notes or details...'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      widget.onUpdateTask?.call(index,
                          category: editCat,
                          priority: editPri,
                          dueDate: editDue,
                          clearDueDate: editDue == null,
                          notes: notesCtrl.text);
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
    ).whenComplete(notesCtrl.dispose);
  }

  List<int> _filtered() {
    final q = _query.trim().toLowerCase();
    final out = <int>[];
    for (int i = 0; i < widget.tasks.length; i++) {
      final t = widget.tasks[i];
      if (_filterCategory != 'All' && t.category != _filterCategory) continue;
      if (_filterPriority != 'All' && t.priority != _filterPriority) continue;
      if (_filterStatus == 'Pending' && t.isCompleted) continue;
      if (_filterStatus == 'Completed' && !t.isCompleted) continue;
      if (q.isNotEmpty &&
          !t.title.toLowerCase().contains(q) &&
          !t.category.toLowerCase().contains(q) &&
          !t.notes.toLowerCase().contains(q)) {
        continue;
      }
      out.add(i);
    }
    return out;
  }

  bool get _hasFilter =>
      _filterCategory != 'All' ||
      _filterPriority != 'All' ||
      _filterStatus != 'All';

  void _resetFilters() => setState(() {
        _filterCategory = 'All';
        _filterPriority = 'All';
        _filterStatus = 'All';
      });

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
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
              ]),
              const SizedBox(height: 14),
              _filterSection('Status', ['All', 'Pending', 'Completed'],
                  _filterStatus,
                  (v) => setSheet(() => setState(() => _filterStatus = v))),
              const SizedBox(height: 14),
              _filterSection('Category', ['All', ...Task.categories],
                  _filterCategory,
                  (v) => setSheet(() => setState(() => _filterCategory = v))),
              const SizedBox(height: 14),
              _filterSection('Priority', ['All', ...Task.priorities],
                  _filterPriority,
                  (v) => setSheet(() => setState(() => _filterPriority = v))),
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

  Widget _filterSection(String title, List<String> options, String selected,
      ValueChanged<String> onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: options
              .map((o) => ChoiceChip(
                    label: Text(o),
                    selected: selected == o,
                    onSelected: (_) => onSelect(o),
                  ))
              .toList(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _taskCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.tasks.length;
    final done = widget.tasks.where((t) => t.isCompleted).length;
    final pending = total - done;
    final progress = total == 0 ? 0.0 : done / total;
    final dueText = Task(title: '', dueDate: _dueDate).formattedDueDate;
    final indices = _filtered();

    return CustomScrollView(
      slivers: [
        // ── Top header card ──────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            decoration: const BoxDecoration(
              color: AppTheme.primaryDark,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Tasks',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total == 0
                          ? 'No tasks yet. Add one below.'
                          : '$done of $total tasks completed',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFD1D5DB),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Mini progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFF374151),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Three stat chips
                    Row(
                      children: [
                        _StatChip(label: 'Total', value: '$total'),
                        const SizedBox(width: 8),
                        _StatChip(label: 'Done', value: '$done', highlight: true),
                        const SizedBox(width: 8),
                        _StatChip(label: 'Pending', value: '$pending'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── Add task row ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: const Color(0xFFF3F4F6),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextField(
                              controller: _taskCtrl,
                              decoration: const InputDecoration(
                                hintText: 'What do you need to do?',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                fillColor: Colors.white,
                              ),
                              onSubmitted: (_) => _submit(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: const Text('Add'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _ChipMenu(
                            icon: Icons.folder_outlined,
                            label: _category,
                            options: Task.categories,
                            onSelected: (v) => setState(() => _category = v),
                          ),
                          const SizedBox(width: 6),
                          _ChipMenu(
                            icon: Icons.flag_outlined,
                            label: _priority,
                            options: Task.priorities,
                            onSelected: (v) => setState(() => _priority = v),
                          ),
                          const SizedBox(width: 6),
                          _PillBtn(
                            icon: Icons.calendar_month_rounded,
                            label: dueText ?? 'Due date',
                            active: _dueDate != null,
                            onTap: _pickDate,
                          ),
                          const SizedBox(width: 6),
                          _PillBtn(
                            icon: Icons.sticky_note_2_outlined,
                            label: _notes.isEmpty ? 'Notes' : 'Note added',
                            active: _notes.isNotEmpty,
                            onTap: _editNotes,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── List header ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Task List',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Filter',
                      icon: const Icon(Icons.tune_rounded,
                          color: AppTheme.textSecondary, size: 20),
                      onPressed: _showFilterSheet,
                    ),
                    if (_hasFilter)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: _showSearch ? 'Close search' : 'Search',
                  icon: Icon(
                    _showSearch ? Icons.close_rounded : Icons.search_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchCtrl.clear();
                      _query = '';
                    }
                  }),
                ),
              ],
            ),
          ),
        ),

        // ── Search bar (compact) ─────────────────────────────────
        if (_showSearch)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search tasks...',
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                    fillColor: Colors.white,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            ),
          ),

        // ── Active filter chips ──────────────────────────────────
        if (_hasFilter)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (_filterStatus != 'All')
                      _ActiveChip(
                          label: _filterStatus,
                          onRemove: () =>
                              setState(() => _filterStatus = 'All')),
                    if (_filterCategory != 'All') ...[
                      const SizedBox(width: 6),
                      _ActiveChip(
                          label: _filterCategory,
                          onRemove: () =>
                              setState(() => _filterCategory = 'All')),
                    ],
                    if (_filterPriority != 'All') ...[
                      const SizedBox(width: 6),
                      _ActiveChip(
                          label: _filterPriority,
                          onRemove: () =>
                              setState(() => _filterPriority = 'All')),
                    ],
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _resetFilters,
                      child: const Text('Clear all',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary)),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // ── Task list ────────────────────────────────────────────
        if (total == 0)
          const SliverFillRemaining(child: _EmptyState())
        else if (indices.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Text('No tasks match your filters.',
                  style: TextStyle(color: AppTheme.textSecondary)),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: indices.length,
                    itemBuilder: (ctx, i) {
                      final idx = indices[i];
                      return TaskTile(
                        task: widget.tasks[idx],
                        onToggle: () => widget.onToggleTask(idx),
                        onDelete: () => widget.onDeleteTask?.call(idx),
                        onTap: () => _openDetails(idx),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

    return Column(
      children: [
        // ── Top header card ──────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: const BoxDecoration(
            color: AppTheme.primaryDark,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Academic Tasks',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                total == 0
                    ? 'No tasks yet. Add one below.'
                    : '$done of $total tasks completed',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFD1D5DB),
                ),
              ),
              const SizedBox(height: 14),
              // Mini progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFF374151),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              ),
              const SizedBox(height: 10),
              // Three stat chips
              Row(
                children: [
                  _StatChip(label: 'Total', value: '$total'),
                  const SizedBox(width: 8),
                  _StatChip(
                      label: 'Done',
                      value: '$done',
                      highlight: true),
                  const SizedBox(width: 8),
                  _StatChip(label: 'Pending', value: '$pending'),
                ],
              ),
            ],
          ),
        ),

        // ── Add task row ─────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          color: const Color(0xFFF3F4F6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _taskCtrl,
                        decoration: const InputDecoration(
                          hintText: 'What do you need to do?',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          fillColor: Colors.white,
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('Add'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ChipMenu(
                      icon: Icons.folder_outlined,
                      label: _category,
                      options: Task.categories,
                      onSelected: (v) => setState(() => _category = v),
                    ),
                    const SizedBox(width: 6),
                    _ChipMenu(
                      icon: Icons.flag_outlined,
                      label: _priority,
                      options: Task.priorities,
                      onSelected: (v) => setState(() => _priority = v),
                    ),
                    const SizedBox(width: 6),
                    _PillBtn(
                      icon: Icons.calendar_month_rounded,
                      label: dueText ?? 'Due date',
                      active: _dueDate != null,
                      onTap: _pickDate,
                    ),
                    const SizedBox(width: 6),
                    _PillBtn(
                      icon: Icons.sticky_note_2_outlined,
                      label: _notes.isEmpty ? 'Notes' : 'Note added',
                      active: _notes.isNotEmpty,
                      onTap: _editNotes,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── List header ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Task List',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              // Active filter dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Filter',
                    icon: const Icon(Icons.tune_rounded,
                        color: AppTheme.textSecondary, size: 20),
                    onPressed: _showFilterSheet,
                  ),
                  if (_hasFilter)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: _showSearch ? 'Close search' : 'Search',
                icon: Icon(
                  _showSearch
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
                onPressed: () => setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchCtrl.clear();
                    _query = '';
                  }
                }),
              ),
            ],
          ),
        ),

        // ── Search bar (compact) ─────────────────────────────────
        if (_showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  fillColor: Colors.white,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),

        // ── Active filter chips ──────────────────────────────────
        if (_hasFilter)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_filterStatus != 'All')
                    _ActiveChip(
                        label: _filterStatus,
                        onRemove: () =>
                            setState(() => _filterStatus = 'All')),
                  if (_filterCategory != 'All') ...[
                    const SizedBox(width: 6),
                    _ActiveChip(
                        label: _filterCategory,
                        onRemove: () =>
                            setState(() => _filterCategory = 'All')),
                  ],
                  if (_filterPriority != 'All') ...[
                    const SizedBox(width: 6),
                    _ActiveChip(
                        label: _filterPriority,
                        onRemove: () =>
                            setState(() => _filterPriority = 'All')),
                  ],
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _resetFilters,
                    child: const Text('Clear all',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary)),
                  ),
                ],
              ),
            ),
          ),

        // ── Task list ────────────────────────────────────────────
        Expanded(
          child: total == 0
              ? const _EmptyState()
              : indices.isEmpty
                  ? const Center(
                      child: Text('No tasks match your filters.',
                          style:
                              TextStyle(color: AppTheme.textSecondary)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: indices.length,
                      itemBuilder: (ctx, i) {
                        final idx = indices[i];
                        return TaskTile(
                          task: widget.tasks[idx],
                          onToggle: () => widget.onToggleTask(idx),
                          onDelete: () =>
                              widget.onDeleteTask?.call(idx),
                          onTap: () => _openDetails(idx),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

// ── Widgets ────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: highlight
            ? AppTheme.primary
            : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFD1D5DB))),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.task_alt_rounded,
                size: 40, color: AppTheme.primary),
          ),
          const SizedBox(height: 16),
          const Text(
            'No tasks available. Add a new task!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveChip({required this.label, required this.onRemove});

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

class _ChipMenu extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> options;
  final ValueChanged<String> onSelected;

  const _ChipMenu({
    required this.icon,
    required this.label,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (ctx) =>
          options.map((o) => PopupMenuItem(value: o, child: Text(o))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppTheme.primaryDark),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
            const SizedBox(width: 3),
            const Icon(Icons.arrow_drop_down_rounded,
                size: 15, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _PillBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PillBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: active ? AppTheme.primary : AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 13,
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

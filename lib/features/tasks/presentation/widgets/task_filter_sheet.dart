import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/enum_ui_extensions.dart';
import '../../../../domain/entities/entities.dart';

/// 31.01 — 31.06 — TaskFilterSheet handles filter selection for tasks.
///
/// Features selection for status, priority, assigneeId, and due-date range.
class TaskFilterSheet extends StatefulWidget {
  const TaskFilterSheet({
    super.key,
    required this.initialFilter,
    required this.members,
  });

  final TaskFilter initialFilter;
  final List<User> members;

  @override
  State<TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<TaskFilterSheet> {
  TaskStatus? _selectedStatus;
  TaskPriority? _selectedPriority;
  String? _selectedAssigneeId;
  DateTime? _dueDateFrom;
  DateTime? _dueDateTo;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialFilter.status;
    _selectedPriority = widget.initialFilter.priority;
    _selectedAssigneeId = widget.initialFilter.assigneeId;
    _dueDateFrom = widget.initialFilter.dueDateFrom;
    _dueDateTo = widget.initialFilter.dueDateTo;
  }

  // 31.04 — Due-date range selection helpers
  Future<void> _selectDateFrom(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDateFrom ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDateFrom = picked;
      });
    }
  }

  Future<void> _selectDateTo(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDateTo ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDateTo = picked;
      });
    }
  }

  // 31.06 — Clear filters
  void _clearAll() {
    setState(() {
      _selectedStatus = null;
      _selectedPriority = null;
      _selectedAssigneeId = null;
      _dueDateFrom = null;
      _dueDateTo = null;
    });
  }

  void _apply() {
    final newFilter = TaskFilter(
      status: _selectedStatus,
      priority: _selectedPriority,
      assigneeId: _selectedAssigneeId,
      dueDateFrom: _dueDateFrom,
      dueDateTo: _dueDateTo,
    );
    Navigator.of(context).pop(newFilter);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: AppTheme.spacingLg,
        right: AppTheme.spacingLg,
        top: AppTheme.spacingLg,
        bottom: AppTheme.spacingLg + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radiusLarge * 2),
          topRight: Radius.circular(AppTheme.radiusLarge * 2),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Tasks',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                      ),
                ),
                TextButton(
                  onPressed: _clearAll,
                  child: const Text('Reset All'),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppTheme.spacingMd),

            // 31.01 — Status Filter Title
            _buildSectionHeader('Status'),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: 8,
              children: TaskStatus.values.map((status) {
                final isSelected = _selectedStatus == status;
                final statusColor = status.color;
                return ChoiceChip(
                  label: Text(status.name.toUpperCase()),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      _selectedStatus = val ? status : null;
                    });
                  },
                  selectedColor: statusColor.withValues(alpha: 0.2),
                  checkmarkColor: statusColor,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? statusColor
                        : (isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // 31.02 — Priority Filter Title
            _buildSectionHeader('Priority'),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: 8,
              children: TaskPriority.values.map((priority) {
                final isSelected = _selectedPriority == priority;
                final priorityColor = priority.color;
                return ChoiceChip(
                  label: Text(priority.name.toUpperCase()),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      _selectedPriority = val ? priority : null;
                    });
                  },
                  selectedColor: priorityColor.withValues(alpha: 0.2),
                  checkmarkColor: priorityColor,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? priorityColor
                        : (isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // 31.03 — Assignee Filter Title
            _buildSectionHeader('Assignee'),
            const SizedBox(height: AppTheme.spacingSm),
            DropdownButtonFormField<String?>(
              initialValue: _selectedAssigneeId,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingMd,
                  vertical: AppTheme.spacingSm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
              ),
              dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
              hint: const Text('Any Assignee'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Any Assignee'),
                ),
                ...widget.members.map(
                  (m) => DropdownMenuItem<String?>(
                    value: m.id,
                    child: Text(m.name),
                  ),
                ),
              ],
              onChanged: (val) {
                setState(() {
                  _selectedAssigneeId = val;
                });
              },
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // 31.04 — Due-date range Filters
            _buildSectionHeader('Due Date Range'),
            const SizedBox(height: AppTheme.spacingSm),
            Row(
              children: [
                // From Date
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDateFrom(context),
                    icon: const Icon(Icons.calendar_today_rounded, size: 14),
                    label: Text(
                      _dueDateFrom != null
                          ? DateFormat('yyyy-MM-dd').format(_dueDateFrom!)
                          : 'From Date',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                // To Date
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDateTo(context),
                    icon: const Icon(Icons.calendar_today_rounded, size: 14),
                    label: Text(
                      _dueDateTo != null
                          ? DateFormat('yyyy-MM-dd').format(_dueDateTo!)
                          : 'To Date',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXl),

            // Apply Filters Action
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _apply,
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../models/checklist_submission.dart';
import '../../services/checklist_submission_service.dart';
import '../../theme/app_theme.dart';
import '../checklist/submission_detail_screen.dart';

enum _StatusFilter { all, awaiting, defects, reviewed }

/// Admin dashboard over every submitted checklist/inspection: awaiting
/// review, reported defects, already reviewed, filterable by date,
/// department, equipment and submitter.
class ReviewDashboardScreen extends StatefulWidget {
  const ReviewDashboardScreen({super.key});

  @override
  State<ReviewDashboardScreen> createState() => _ReviewDashboardScreenState();
}

class _ReviewDashboardScreenState extends State<ReviewDashboardScreen> {
  _StatusFilter _status = _StatusFilter.all;
  DateTimeRange? _dateRange;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  List<ChecklistSubmission> _applyFilters(List<ChecklistSubmission> all) {
    final query = _searchController.text.trim().toLowerCase();
    return all.where((s) {
      if (_status == _StatusFilter.awaiting && s.reviewed) return false;
      if (_status == _StatusFilter.defects && !s.hasDefect) return false;
      if (_status == _StatusFilter.reviewed && !s.reviewed) return false;
      if (_dateRange != null) {
        final d = s.maintenanceDate;
        if (d.isBefore(_dateRange!.start) || d.isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final haystack =
            '${s.assetId} ${s.department} ${s.location} ${s.submittedByName}'.toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Dashboard')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in _StatusFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_labelFor(f)),
                            selected: _status == f,
                            onSelected: (_) => setState(() => _status = f),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search equipment, department or technician/operator',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.outlined(
                      onPressed: _pickDateRange,
                      icon: const Icon(Icons.date_range_outlined),
                      tooltip: 'Filter by date',
                    ),
                    if (_dateRange != null)
                      IconButton(
                        onPressed: () => setState(() => _dateRange = null),
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear date filter',
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ChecklistSubmission>>(
              stream: ChecklistSubmissionService().watchAll(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final filtered = _applyFilters(snapshot.data!);
                if (filtered.isEmpty) {
                  return const Center(child: Text('No submissions match these filters.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          s.hasDefect ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                          color: s.hasDefect ? AppTheme.defectRed : AppTheme.goodGreen,
                        ),
                        title: Text('${s.assetId} • ${s.department.isEmpty ? s.location : s.department}'),
                        subtitle: Text(
                          '${s.maintenanceDate.day}/${s.maintenanceDate.month}/${s.maintenanceDate.year}'
                          '  •  ${s.submittedByName}'
                          '  •  ${s.reviewed ? 'Reviewed' : 'Awaiting review'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SubmissionDetailScreen(submission: s)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _labelFor(_StatusFilter f) {
    switch (f) {
      case _StatusFilter.all:
        return 'All';
      case _StatusFilter.awaiting:
        return 'Awaiting review';
      case _StatusFilter.defects:
        return 'Defects';
      case _StatusFilter.reviewed:
        return 'Reviewed';
    }
  }
}

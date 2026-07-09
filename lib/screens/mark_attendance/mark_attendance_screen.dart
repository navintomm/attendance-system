import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../models/subject.dart';
import '../../providers/attendance_provider.dart';
import 'package:provider/provider.dart';
import 'student_list_screen.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final String? preselectedDate;
  final int? preselectedHour;
  final String? preselectedSubject;

  const MarkAttendanceScreen({
    super.key,
    this.preselectedDate,
    this.preselectedHour,
    this.preselectedSubject,
  });

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  List<Subject> _subjects = [];
  int _selectedHour = 0;
  String? _selectedSubject;
  late DateTime _date;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _date = widget.preselectedDate != null
        ? DateFormat('dd/MM/yyyy').parse(widget.preselectedDate!)
        : DateTime.now();
    _selectedHour = widget.preselectedHour ?? 0;
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final subs = await DatabaseHelper.instance.getAllSubjects();
    setState(() {
      _subjects = subs;
      if (widget.preselectedSubject != null) {
        _selectedSubject = widget.preselectedSubject;
      } else if (subs.isNotEmpty) {
        _selectedSubject = subs.first.subjectName;
      }
      _loading = false;
    });
  }

  Future<void> _proceed() async {
    if (_selectedSubject == null || _selectedSubject!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a subject')),
      );
      return;
    }

    final formattedDate = DateFormat('dd/MM/yyyy').format(_date);
    final students = await DatabaseHelper.instance.getAllStudents();
    Map<int, int>? existing;

    // Load existing if editing
    if (widget.preselectedDate != null) {
      existing = await DatabaseHelper.instance.getAttendanceForSession(
        date: formattedDate,
        hour: _selectedHour,
        subject: _selectedSubject!,
      );
    }

    if (!mounted) return;
    context.read<AttendanceProvider>().initSession(
          date: _date,
          hour: _selectedHour,
          subject: _selectedSubject!,
          students: students,
          existingStatus: existing,
        );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StudentListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date card
                  const _SectionLabel(label: 'Date'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: colorScheme.primary.withOpacity(0.3)),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            color: colorScheme.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEEE, dd MMMM yyyy').format(_date),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Hour dropdown
                  const _SectionLabel(label: 'Hour'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedHour,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.access_time_rounded),
                    ),
                    items: [
                      const DropdownMenuItem(value: 0, child: Text('None (Optional)')),
                      ...List.generate(
                        7,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('Hour ${i + 1}'),
                        ),
                      )
                    ],
                    onChanged: (v) => setState(() => _selectedHour = v!),
                  ),
                  const SizedBox(height: 24),

                  // Subject dropdown
                  const _SectionLabel(label: 'Subject'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedSubject,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.book_rounded),
                    ),
                    items: _subjects
                        .map((s) => DropdownMenuItem(
                              value: s.subjectName,
                              child: Text(s.subjectName),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedSubject = v),
                  ),
                  const SizedBox(height: 48),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _proceed,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Continue to Student List'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.outline,
        letterSpacing: 0.5,
      ),
    );
  }
}

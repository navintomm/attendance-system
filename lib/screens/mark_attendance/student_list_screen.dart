import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../database/database_helper.dart';
import '../../providers/attendance_provider.dart';
import '../../models/student.dart';
import '../home_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Student> _filtered = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AttendanceProvider>();
    _filtered = List.from(provider.allStudents);
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final query = _searchController.text.trim().toLowerCase();
    final provider = context.read<AttendanceProvider>();
    setState(() {
      if (query.isEmpty) {
        _filtered = List.from(provider.allStudents);
      } else {
        _filtered = provider.allStudents.where((s) {
          return s.name.toLowerCase().contains(query) ||
              s.rollNo.toString().contains(query);
        }).toList();
      }
    });
  }

  Future<void> _saveAttendance() async {
    setState(() => _saving = true);
    final provider = context.read<AttendanceProvider>();
    final formattedDate =
        DateFormat('dd/MM/yyyy').format(provider.date);

    await DatabaseHelper.instance.saveAttendance(
      date: formattedDate,
      hour: provider.hour,
      subject: provider.subject,
      studentStatusMap: provider.statusMap,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    _showSummaryDialog();
  }

  void _showSummaryDialog() {
    final provider = context.read<AttendanceProvider>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AttendanceSummaryDialog(
        presentCount: provider.presentCount,
        absentCount: provider.absentCount,
        date: provider.date,
        hour: provider.hour,
        subject: provider.subject,
        onEdit: () => Navigator.of(ctx).pop(),
        onFinish: () async {
          final absentees = await DatabaseHelper.instance.getAbsenteesForSession(
            date: DateFormat('dd/MM/yyyy').format(provider.date),
            hour: provider.hour,
            subject: provider.subject,
          );
          final msg = _buildWhatsAppMessage(
            date: provider.date,
            hour: provider.hour,
            absentees: absentees.map((a) => '${a.formattedRollNo} - ${a.name}').toList(),
          );
          await Clipboard.setData(ClipboardData(text: msg));
          if (!ctx.mounted) return;
          Navigator.of(ctx).pop();
          if (!mounted) return;
          _showShareOptions(msg);
        },
      ),
    );
  }

  String _buildWhatsAppMessage({
    required DateTime date,
    required int hour,
    required List<String> absentees,
  }) {
    final dateStr = DateFormat('dd/MM/yyyy').format(date);
    final hourStr = hour > 0 ? '\n\nHour : $hour' : '';
    if (absentees.isEmpty) {
      return 'Date : $dateStr$hourStr\n\nNo Absentees';
    }
    final absenteeList = absentees.join('\n');
    return 'Date : $dateStr$hourStr\n\nAbsentees\n\n$absenteeList';
  }

  void _showShareOptions(String message) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.green.shade600, size: 28),
                  const SizedBox(width: 10),
                  const Text('Attendance Saved!',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              Text('Message copied to clipboard',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                      fontSize: 14)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    final encoded = Uri.encodeComponent(message);
                    final uri = Uri.parse('whatsapp://send?text=$encoded');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    } else {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('WhatsApp not installed')),
                        );
                      }
                    }
                  },
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366)),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Share to WhatsApp'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Go to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Consumer<AttendanceProvider>(
      builder: (context, provider, _) {
        final presentCount = provider.presentCount;
        final absentCount = provider.absentCount;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mark Students',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                Text(provider.hour > 0 ? 'Hour ${provider.hour} · ${provider.subject}' : provider.subject,
                    style: TextStyle(
                        fontSize: 12, color: colorScheme.primary)),
              ],
            ),
          ),
          body: Column(
            children: [
              // Search bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search by name or roll number...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),

              // Stats row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _StatChip(
                        label: '$presentCount Present',
                        color: Colors.green.shade600),
                    const SizedBox(width: 10),
                    _StatChip(
                        label: '$absentCount Absent',
                        color: Colors.red.shade600),
                  ],
                ),
              ),

              // Student list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: _filtered.length,
                  itemBuilder: (context, i) {
                    final student = _filtered[i];
                    final status = provider.statusMap[student.id!] ?? 0;
                    final isPresent = status == 0;
                    return _StudentTile(
                      student: student,
                      isPresent: isPresent,
                      onTap: () =>
                          provider.toggleStatus(student.id!),
                    );
                  },
                ),
              ),
            ],
          ),

          // Save button
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveAttendance,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Saving...' : 'Save Attendance'),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final Student student;
  final bool isPresent;
  final VoidCallback onTap;

  const _StudentTile({
    required this.student,
    required this.isPresent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isPresent
            ? Theme.of(context).cardTheme.color
            : Colors.red.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isPresent
                        ? colorScheme.primaryContainer
                        : Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    student.formattedRollNo,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isPresent
                          ? colorScheme.primary
                          : Colors.red.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    student.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isPresent
                          ? colorScheme.onSurface
                          : Colors.red.shade700,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isPresent
                      ? const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF16A34A), size: 26, key: ValueKey(true))
                      : const Icon(Icons.cancel_rounded,
                          color: Color(0xFFDC2626), size: 26, key: ValueKey(false)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttendanceSummaryDialog extends StatelessWidget {
  final int presentCount;
  final int absentCount;
  final DateTime date;
  final int hour;
  final String subject;
  final VoidCallback onEdit;
  final VoidCallback onFinish;

  const _AttendanceSummaryDialog({
    required this.presentCount,
    required this.absentCount,
    required this.date,
    required this.hour,
    required this.subject,
    required this.onEdit,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Icon(Icons.check_circle_rounded,
              color: Colors.green.shade600, size: 28),
          const SizedBox(width: 10),
          const Text('Attendance Saved',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          const SizedBox(height: 12),
          _SummaryRow(
              label: 'Present',
              value: '$presentCount',
              color: Colors.green.shade700),
          const SizedBox(height: 8),
          _SummaryRow(
              label: 'Absent',
              value: '$absentCount',
              color: Colors.red.shade700),
          const SizedBox(height: 16),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_rounded, size: 18),
          label: const Text('Edit'),
        ),
        FilledButton.icon(
          onPressed: onFinish,
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Finish & Copy'),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryRow(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(value,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ),
      ],
    );
  }
}

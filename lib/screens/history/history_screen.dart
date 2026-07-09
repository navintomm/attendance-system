import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../database/database_helper.dart';
import '../../models/attendance_record.dart';
import '../mark_attendance/mark_attendance_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<AttendanceSession> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final sessions = await DatabaseHelper.instance.getAttendanceSessions();
    setState(() {
      _sessions = sessions;
      _loading = false;
    });
  }

  String _buildWhatsAppMessage({
    required String date,
    required int hour,
    required List<AbsenteeInfo> absentees,
  }) {
    final hourStr = hour > 0 ? '\n\nHour : $hour' : '';
    if (absentees.isEmpty) {
      return 'Date : $date$hourStr\n\nNo Absentees';
    }
    final list = absentees
        .map((a) => '${a.formattedRollNo} - ${a.name}')
        .join('\n');
    return 'Date : $date$hourStr\n\nAbsentees\n\n$list';
  }

  void _onSessionTap(AttendanceSession session) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.hour > 0 ? '${_formatDateDisplay(session.date)} · Hour ${session.hour}' : _formatDateDisplay(session.date),
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(session.subject,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                      fontSize: 14)),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.visibility_rounded,
                      color: Colors.blue),
                ),
                title: const Text('View Attendance'),
                onTap: () {
                  Navigator.pop(ctx);
                  _viewSession(session);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.orange),
                ),
                title: const Text('Edit Attendance'),
                onTap: () {
                  Navigator.pop(ctx);
                  _editSession(session);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Color(0xFF25D366)),
                ),
                title: const Text('Regenerate WhatsApp Message'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _regenerateMessage(session);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewSession(AttendanceSession session) async {
    final statusMap = await DatabaseHelper.instance.getAttendanceForSession(
      date: session.date,
      hour: session.hour,
      subject: session.subject,
    );
    final students = await DatabaseHelper.instance.getAllStudents();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(children: [
                Expanded(
                    child: Text(
                        session.hour > 0 ? '${_formatDateDisplay(session.date)} · Hour ${session.hour}' : _formatDateDisplay(session.date),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold))),
                IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded))
              ]),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: students.length,
                itemBuilder: (_, i) {
                  final s = students[i];
                  final isPresent = (statusMap[s.id!] ?? 0) == 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isPresent
                            ? Theme.of(context).cardTheme.color
                            : Colors.red.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(s.formattedRollNo,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isPresent
                                      ? Theme.of(context)
                                          .colorScheme
                                          .primary
                                      : Colors.red.shade700)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(s.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500))),
                          Icon(
                              isPresent
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: isPresent
                                  ? Colors.green.shade600
                                  : Colors.red.shade600,
                              size: 22),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editSession(AttendanceSession session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MarkAttendanceScreen(
          preselectedDate: session.date,
          preselectedHour: session.hour,
          preselectedSubject: session.subject,
        ),
      ),
    ).then((_) => _loadSessions());
  }

  Future<void> _regenerateMessage(AttendanceSession session) async {
    final absentees = await DatabaseHelper.instance.getAbsenteesForSession(
      date: session.date,
      hour: session.hour,
      subject: session.subject,
    );
    final msg = _buildWhatsAppMessage(
      date: session.date,
      hour: session.hour,
      absentees: absentees,
    );
    await Clipboard.setData(ClipboardData(text: msg));
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Icon(Icons.copy_rounded,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                const Text('Copied to Clipboard',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(msg, style: const TextStyle(fontSize: 13)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    final encoded = Uri.encodeComponent(msg);
                    final uri =
                        Uri.parse('whatsapp://send?text=$encoded');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366)),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Share to WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateDisplay(String date) {
    try {
      final parsed = DateFormat('dd/MM/yyyy').parse(date);
      return DateFormat('dd MMM').format(parsed);
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded,
                          size: 64, color: colorScheme.outlineVariant),
                      const SizedBox(height: 16),
                      Text('No attendance records yet',
                          style: TextStyle(
                              color: colorScheme.outline, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _sessions.length,
                  itemBuilder: (context, i) {
                    final s = _sessions[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _onSessionTap(s),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _formatDateDisplay(s.date)
                                            .split(' ')[0],
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.primary),
                                      ),
                                      Text(
                                        _formatDateDisplay(s.date)
                                            .split(' ')[1],
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: colorScheme.primary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (s.hour > 0)
                                        Text('Hour ${s.hour}',
                                            style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold)),
                                      Text(s.subject,
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: colorScheme.outline)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: s.absentCount == 0
                                        ? Colors.green.withOpacity(0.12)
                                        : Colors.red.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    s.absentCount == 0
                                        ? 'All Present'
                                        : '${s.absentCount} Absent',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: s.absentCount == 0
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

import 'package:flutter/foundation.dart';
import '../models/student.dart';

class AttendanceProvider extends ChangeNotifier {
  // Current session state
  DateTime _date = DateTime.now();
  int _hour = 1;
  String _subject = '';

  // studentId -> status (0=present, 1=absent)
  Map<int, int> _statusMap = {};
  List<Student> _allStudents = [];

  DateTime get date => _date;
  int get hour => _hour;
  String get subject => _subject;
  Map<int, int> get statusMap => _statusMap;
  List<Student> get allStudents => _allStudents;

  int get presentCount =>
      _statusMap.values.where((v) => v == 0).length;
  int get absentCount =>
      _statusMap.values.where((v) => v == 1).length;

  void initSession({
    required DateTime date,
    required int hour,
    required String subject,
    required List<Student> students,
    Map<int, int>? existingStatus,
  }) {
    _date = date;
    _hour = hour;
    _subject = subject;
    _allStudents = students;
    if (existingStatus != null) {
      _statusMap = Map.from(existingStatus);
    } else {
      // Default all to present (0)
      _statusMap = {for (final s in students) s.id!: 0};
    }
    notifyListeners();
  }

  void toggleStatus(int studentId) {
    _statusMap[studentId] = (_statusMap[studentId] == 0) ? 1 : 0;
    notifyListeners();
  }

  void reset() {
    _statusMap = {};
    _allStudents = [];
    notifyListeners();
  }
}

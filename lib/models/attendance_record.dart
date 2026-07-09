class AttendanceRecord {
  final int? id;
  final String date;
  final int hour;
  final String subject;
  final int studentId;
  final int status; // 0=Present, 1=Absent

  AttendanceRecord({
    this.id,
    required this.date,
    required this.hour,
    required this.subject,
    required this.studentId,
    required this.status,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) =>
      AttendanceRecord(
        id: map['id'] as int?,
        date: map['date'] as String,
        hour: map['hour'] as int,
        subject: map['subject'] as String,
        studentId: map['studentId'] as int,
        status: map['status'] as int,
      );
}

class AttendanceSession {
  final String date;
  final int hour;
  final String subject;
  final int absentCount;

  AttendanceSession({
    required this.date,
    required this.hour,
    required this.subject,
    required this.absentCount,
  });

  factory AttendanceSession.fromMap(Map<String, dynamic> map) =>
      AttendanceSession(
        date: map['date'] as String,
        hour: map['hour'] as int,
        subject: map['subject'] as String,
        absentCount: (map['absentCount'] as num?)?.toInt() ?? 0,
      );
}

class AbsenteeInfo {
  final int rollNo;
  final String name;

  AbsenteeInfo({required this.rollNo, required this.name});

  String get formattedRollNo => rollNo.toString().padLeft(2, '0');
}

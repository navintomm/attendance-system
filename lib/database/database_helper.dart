import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/attendance_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('attendease.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rollNo INTEGER NOT NULL,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subjectName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        hour INTEGER NOT NULL,
        subject TEXT NOT NULL,
        studentId INTEGER NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (studentId) REFERENCES students(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY,
        pin TEXT NOT NULL,
        darkMode INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed students
    final students = _getDefaultStudents();
    for (final s in students) {
      await db.insert('students', s.toMap());
    }

    // Seed subjects
    final subjects = [
      'Power System Engineering',
      'Compiler Design',
      'Web Technology',
      'Project',
      'Other',
    ];
    for (final name in subjects) {
      await db.insert('subjects', {'subjectName': name});
    }
  }

  List<Student> _getDefaultStudents() {
    return [
      Student(rollNo: 1, name: 'AASHIQ VENUGOPAL'),
      Student(rollNo: 2, name: 'ABHAV RAJIT NAIR'),
      Student(rollNo: 3, name: 'ABHINAV A'),
      Student(rollNo: 4, name: 'ABHISHEK J'),
      Student(rollNo: 5, name: 'ABRAHAM JACOB PALAMOOTIL'),
      Student(rollNo: 6, name: 'ABRAHAM MANOJ'),
      Student(rollNo: 7, name: 'ADITHYA B M'),
      Student(rollNo: 8, name: 'ADITYA BRIJESH'),
      Student(rollNo: 9, name: 'ADITHYA LALIT'),
      Student(rollNo: 10, name: 'ADITHYA S KRISHNA'),
      Student(rollNo: 11, name: 'ADITHYAN J'),
      Student(rollNo: 12, name: 'ADVAITH P SHENOI'),
      Student(rollNo: 13, name: 'ADVAITH RENJITH'),
      Student(rollNo: 14, name: 'AKHILA N A'),
      Student(rollNo: 16, name: 'AMAL S SHAFEEK'),
      Student(rollNo: 17, name: 'AMAN KHAN S'),
      Student(rollNo: 18, name: 'ANANDHU V J'),
      Student(rollNo: 19, name: 'ANEETA SIBI'),
      Student(rollNo: 20, name: 'ANNA SUSAN GEORGE'),
      Student(rollNo: 21, name: 'ARDRA S'),
      Student(rollNo: 22, name: 'AROMAL R CHANDRAN'),
      Student(rollNo: 23, name: 'ASHTAMI VISWANATH'),
      Student(rollNo: 24, name: 'BHADHRA G NAIR'),
      Student(rollNo: 25, name: 'BIJOY BAIJU'),
      Student(rollNo: 26, name: 'DEEPTHE S'),
      Student(rollNo: 27, name: 'DHIYA K'),
      Student(rollNo: 28, name: 'ELVIS MATHEWS OLICKAL'),
      Student(rollNo: 30, name: 'GOURI NANDANA M'),
      Student(rollNo: 31, name: 'HANOK SAMUEL BOBAN'),
      Student(rollNo: 32, name: 'HARINARAYAN S NAIR'),
      Student(rollNo: 33, name: 'JAYASREE G KALKURA'),
      Student(rollNo: 34, name: 'JITHIN RAJESH'),
      Student(rollNo: 35, name: 'MANURAJ M S'),
      Student(rollNo: 36, name: 'MEENAKSHI M S'),
      Student(rollNo: 37, name: 'MOHAMMED ADNAN R'),
      Student(rollNo: 38, name: 'NAMITHA MOHAN'),
      Student(rollNo: 40, name: 'NAVIN TOM BABU'),
      Student(rollNo: 41, name: 'NEIL PHILIP KOSHY'),
      Student(rollNo: 42, name: 'NEIL VARGHESE'),
      Student(rollNo: 43, name: 'NIRANJAN BABU J'),
      Student(rollNo: 44, name: 'NIRANJAN S'),
      Student(rollNo: 45, name: 'PRATHYUSHA N NAIR'),
      Student(rollNo: 47, name: 'R ATUL KRISHNAN'),
      Student(rollNo: 48, name: 'RYAN MATHEW MANUAL'),
      Student(rollNo: 50, name: 'SABEEH AHAMED P S'),
      Student(rollNo: 51, name: 'SANTHAM U'),
      Student(rollNo: 52, name: 'SAURAV G NAIR'),
      Student(rollNo: 53, name: 'SHIBIN S R'),
      Student(rollNo: 54, name: 'SNEHA S R'),
      Student(rollNo: 55, name: 'SOORAJ RAJESH PILLAI'),
      Student(rollNo: 56, name: 'SREERAM R NAIR'),
      Student(rollNo: 57, name: 'UTHARA R PILLAI'),
      Student(rollNo: 58, name: 'V ARNAV'),
      Student(rollNo: 59, name: 'V S SIVAPRIYA'),
      Student(rollNo: 60, name: 'V SRIDHAR'),
      Student(rollNo: 61, name: 'ADITYA NARAYAN PREMKISHORE'),
      Student(rollNo: 62, name: 'NAYANA PRADEEP'),
    ];
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  Future<String?> getPin() async {
    final db = await database;
    final maps = await db.query('settings', limit: 1);
    if (maps.isEmpty) return null;
    return maps.first['pin'] as String?;
  }

  Future<void> savePin(String pin) async {
    final db = await database;
    final maps = await db.query('settings', limit: 1);
    if (maps.isEmpty) {
      await db.insert('settings', {'id': 1, 'pin': pin, 'darkMode': 0});
    } else {
      await db.update('settings', {'pin': pin}, where: 'id = ?', whereArgs: [1]);
    }
  }

  Future<bool> getDarkMode() async {
    final db = await database;
    final maps = await db.query('settings', limit: 1);
    if (maps.isEmpty) return false;
    return (maps.first['darkMode'] as int) == 1;
  }

  Future<void> saveDarkMode(bool value) async {
    final db = await database;
    final maps = await db.query('settings', limit: 1);
    if (maps.isEmpty) {
      await db.insert('settings', {'id': 1, 'pin': '', 'darkMode': value ? 1 : 0});
    } else {
      await db.update('settings', {'darkMode': value ? 1 : 0},
          where: 'id = ?', whereArgs: [1]);
    }
  }

  // ── Students ──────────────────────────────────────────────────────────────

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'rollNo ASC');
    return maps.map((m) => Student.fromMap(m)).toList();
  }

  // ── Subjects ──────────────────────────────────────────────────────────────

  Future<List<Subject>> getAllSubjects() async {
    final db = await database;
    final maps = await db.query('subjects', orderBy: 'id ASC');
    return maps.map((m) => Subject.fromMap(m)).toList();
  }

  Future<void> addSubject(String name) async {
    final db = await database;
    await db.insert('subjects', {'subjectName': name});
  }

  Future<void> deleteSubject(int id) async {
    final db = await database;
    await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  // ── Attendance ────────────────────────────────────────────────────────────

  Future<void> saveAttendance({
    required String date,
    required int hour,
    required String subject,
    required Map<int, int> studentStatusMap, // studentId -> status
  }) async {
    final db = await database;
    // Delete existing records for same date+hour+subject (for edit flow)
    await db.delete(
      'attendance',
      where: 'date = ? AND hour = ? AND subject = ?',
      whereArgs: [date, hour, subject],
    );
    final batch = db.batch();
    for (final entry in studentStatusMap.entries) {
      batch.insert('attendance', {
        'date': date,
        'hour': hour,
        'subject': subject,
        'studentId': entry.key,
        'status': entry.value,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<AttendanceSession>> getAttendanceSessions() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT date, hour, subject,
             SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) as absentCount
      FROM attendance
      GROUP BY date, hour, subject
      ORDER BY date DESC, hour DESC
    ''');
    return rows.map((r) => AttendanceSession.fromMap(r)).toList();
  }

  Future<Map<int, int>> getAttendanceForSession({
    required String date,
    required int hour,
    required String subject,
  }) async {
    final db = await database;
    final rows = await db.query(
      'attendance',
      where: 'date = ? AND hour = ? AND subject = ?',
      whereArgs: [date, hour, subject],
    );
    return {for (final r in rows) r['studentId'] as int: r['status'] as int};
  }

  Future<List<AbsenteeInfo>> getAbsenteesForSession({
    required String date,
    required int hour,
    required String subject,
  }) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT s.rollNo, s.name
      FROM attendance a
      JOIN students s ON a.studentId = s.id
      WHERE a.date = ? AND a.hour = ? AND a.subject = ? AND a.status = 1
      ORDER BY s.rollNo ASC
    ''', [date, hour, subject]);
    return rows
        .map((r) => AbsenteeInfo(
              rollNo: r['rollNo'] as int,
              name: r['name'] as String,
            ))
        .toList();
  }

  Future<bool> sessionExists(String date, int hour, String subject) async {
    final db = await database;
    final rows = await db.query(
      'attendance',
      where: 'date = ? AND hour = ? AND subject = ?',
      whereArgs: [date, hour, subject],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}

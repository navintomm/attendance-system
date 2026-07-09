class Subject {
  final int? id;
  final String subjectName;

  Subject({this.id, required this.subjectName});

  factory Subject.fromMap(Map<String, dynamic> map) => Subject(
        id: map['id'] as int?,
        subjectName: map['subjectName'] as String,
      );
}

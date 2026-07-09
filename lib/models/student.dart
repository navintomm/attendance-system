class Student {
  final int? id;
  final int rollNo;
  final String name;

  Student({this.id, required this.rollNo, required this.name});

  Map<String, dynamic> toMap() => {'rollNo': rollNo, 'name': name};

  factory Student.fromMap(Map<String, dynamic> map) => Student(
        id: map['id'] as int?,
        rollNo: map['rollNo'] as int,
        name: map['name'] as String,
      );

  String get formattedRollNo => rollNo.toString().padLeft(2, '0');
}

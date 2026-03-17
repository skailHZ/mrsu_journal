class StudentSemester {
  final List<RecordBook> recordBooks;
  final String year;
  final int period;

  StudentSemester({
    required this.recordBooks,
    required this.year,
    required this.period,
  });

  factory StudentSemester.fromJson(Map<String, dynamic> json) {
    var list = json['RecordBooks'] as List;
    List<RecordBook> recordBooksList = list.map((i) => RecordBook.fromJson(i)).toList();

    return StudentSemester(
      recordBooks: recordBooksList,
      year: json['Year'] ?? '',
      period: json['Period'] ?? 0,
    );
  }
}

class RecordBook {
  final String faculty;
  final List<SemesterDiscipline> disciplines;

  RecordBook({
    required this.faculty,
    required this.disciplines,
  });

  factory RecordBook.fromJson(Map<String, dynamic> json) {
    var list = json['Disciplines'] as List;
    List<SemesterDiscipline> discList = list.map((i) => SemesterDiscipline.fromJson(i)).toList();

    return RecordBook(
      faculty: json['Faculty'] ?? '',
      disciplines: discList,
    );
  }
}

class SemesterDiscipline {
  final int id;
  final String title;
  final String periodString;
  final String? teacherName;

  SemesterDiscipline({
    required this.id,
    required this.title,
    required this.periodString,
    this.teacherName,
  });

  factory SemesterDiscipline.fromJson(Map<String, dynamic> json) {
    return SemesterDiscipline(
      id: json['Id'],
      title: json['Title'] ?? '',
      periodString: json['PeriodString'] ?? '',
      teacherName: json['TeacherName'],
    );
  }
}
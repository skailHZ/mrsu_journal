import 'user.dart'; // Для класса Photo

class ScheduleResponse {
  final List<ScheduleItem> items;

  ScheduleResponse({required this.items});

  // API возвращает массив [...], поэтому парсим список
  static List<ScheduleItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => ScheduleItem.fromJson(json)).toList();
  }
}

class ScheduleItem {
  final TimeTable timeTable;

  ScheduleItem({required this.timeTable});

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      timeTable: TimeTable.fromJson(json['TimeTable']),
    );
  }
}

class TimeTable {
  final List<Lesson> lessons;

  TimeTable({required this.lessons});

  factory TimeTable.fromJson(Map<String, dynamic> json) {
    var list = json['Lessons'] as List;
    List<Lesson> lessonsList = list.map((i) => Lesson.fromJson(i)).toList();
    return TimeTable(lessons: lessonsList);
  }
}

class Lesson {
  final int number; // Номер пары
  final List<Discipline> disciplines;

  Lesson({required this.number, required this.disciplines});

  factory Lesson.fromJson(Map<String, dynamic> json) {
    var list = json['Disciplines'] as List;
    List<Discipline> disciplinesList = list.map((i) => Discipline.fromJson(i)).toList();
    return Lesson(number: json['Number'], disciplines: disciplinesList);
  }
}

class Discipline {
  final int id;
  final String title;
  final int subgroupNumber; // 0 - общая, 1 или 2 - подгруппа
  final Teacher? teacher;
  final Auditorium? auditorium;

  Discipline({
    required this.id,
    required this.title,
    required this.subgroupNumber,
    this.teacher,
    this.auditorium,
  });

  factory Discipline.fromJson(Map<String, dynamic> json) {
    return Discipline(
      id: json['Id'],
      title: json['Title'] ?? '',
      subgroupNumber: json['SubgroupNumber'] ?? 0,
      teacher: json['Teacher'] != null ? Teacher.fromJson(json['Teacher']) : null,
      auditorium: json['Auditorium'] != null ? Auditorium.fromJson(json['Auditorium']) : null,
    );
  }
}

class Teacher {
  final String fio;
  final Photo? photo;

  Teacher({required this.fio, this.photo});

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      fio: json['FIO'] ?? '',
      photo: json['Photo'] != null ? Photo.fromJson(json['Photo']) : null,
    );
  }
}

class Auditorium {
  final String number;
  final String campusTitle;

  Auditorium({required this.number, required this.campusTitle});

  factory Auditorium.fromJson(Map<String, dynamic> json) {
    return Auditorium(
      number: json['Number'] ?? '',
      campusTitle: json['CampusTitle'] ?? '',
    );
  }
}
class StudentRatingPlanResponse {
  final List<Section> sections;

  StudentRatingPlanResponse({required this.sections});

  factory StudentRatingPlanResponse.fromJson(Map<String, dynamic> json) {
    var list = json['Sections'] as List;
    List<Section> sectionsList = list.map((i) => Section.fromJson(i)).toList();
    return StudentRatingPlanResponse(sections: sectionsList);
  }
}

class Section {
  final int id;
  final String title;
  final int order;
  final List<ControlDot> controlDots;

  Section({
    required this.id,
    required this.title,
    required this.order,
    required this.controlDots,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    var list = json['ControlDots'] as List;
    List<ControlDot> dotsList = list.map((i) => ControlDot.fromJson(i)).toList();
    return Section(
      id: json['Id'],
      title: json['Title'] ?? 'Без названия',
      order: json['Order'] ?? 0,
      controlDots: dotsList,
    );
  }
}

class ControlDot {
  final int id;
  final String title;
  final String? date;
  final double maxBall;
  final Mark? mark;
  final Report? report;

  ControlDot({
    required this.id,
    required this.title,
    this.date,
    required this.maxBall,
    this.mark,
    this.report,
  });

  factory ControlDot.fromJson(Map<String, dynamic> json) {
    return ControlDot(
      id: json['Id'],
      title: json['Title'] ?? '',
      date: json['Date'],
      maxBall: (json['MaxBall'] ?? 0).toDouble(),
      mark: json['Mark'] != null ? Mark.fromJson(json['Mark']) : null,
      report: json['Report'] != null ? Report.fromJson(json['Report']) : null,
    );
  }
}

class Mark {
  final double ball;

  Mark({required this.ball});

  factory Mark.fromJson(Map<String, dynamic> json) {
    return Mark(ball: (json['Ball'] ?? 0).toDouble());
  }
}

class Report {
  final DocFile? docFile;

  Report({this.docFile});

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      docFile: json['DocFile'] != null ? DocFile.fromJson(json['DocFile']) : null,
    );
  }
}

class DocFile {
  final String url;
  final String fileName;

  DocFile({required this.url, required this.fileName});

  factory DocFile.fromJson(Map<String, dynamic> json) {
    return DocFile(
      url: json['URL'] ?? '',
      fileName: json['FileName'] ?? 'report',
    );
  }
}
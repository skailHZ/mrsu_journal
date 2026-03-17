class User {
  final String id;
  final String userName;
  final String fio;
  final String? email;
  final String? studentCod;
  final String? birthDate;
  final Photo? photo;

  User({
    required this.id,
    required this.userName,
    required this.fio,
    this.email,
    this.studentCod,
    this.birthDate,
    this.photo,
  });

  // Аналог Gson (парсинг из JSON)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['Id'] ?? '',
      userName: json['UserName'] ?? '',
      fio: json['FIO'] ?? '',
      email: json['Email'],
      studentCod: json['StudentCod'],
      birthDate: json['BirthDate'],
      photo: json['Photo'] != null ? Photo.fromJson(json['Photo']) : null,
    );
  }
}

class Photo {
  final String urlSmall;
  final String urlMedium;

  Photo({required this.urlSmall, required this.urlMedium});

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      urlSmall: json['UrlSmall'] ?? '',
      urlMedium: json['UrlMedium'] ?? '',
    );
  }
}
import 'package:dio/dio.dart';
import '../models/access_token_message.dart';
import '../models/user.dart';
import '../models/schedule_model.dart';
import '../models/semester_model.dart';
import '../models/rating_plan_model.dart';
import 'storage_service.dart';

class ApiService {
  final Dio _dio = Dio();
  final StorageService _storageService = StorageService();

  // 1. Получение токена (аналог getAccessTokenRequest)
  Future<void> login(String username, String password) async {
    try {
      // Отправляем POST запрос
      final response = await _dio.post(
        'https://p.mrsu.ru/OAuth/Token',
        data: {
          'username': username,
          'password': password,
          'client_id': '8',
          'client_secret': 'qweasd',
          'grant_type': 'password',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      // Парсим ответ
      final tokenMessage = AccessTokenMessage.fromJson(response.data);
      
      // Сохраняем в SharedPreferences
      await _storageService.saveTokens(
        accessToken: tokenMessage.accessToken,
        refreshToken: tokenMessage.refreshToken,
        expiresInSeconds: tokenMessage.expiresIn,
      );
      
    } on DioException catch (e) {
      // Обработка ошибок (как у тебя в Kotlin)
      if (e.response?.statusCode == 400) {
        throw Exception('Некорректные данные. Проверьте логин и пароль.');
      } else if (e.response != null && e.response!.statusCode! >= 500) {
        throw Exception('Технические работы на сервере. Попробуйте позже.');
      } else {
        throw Exception('Ошибка сети. Проверьте интернет-соединение.');
      }
    }
  }

  // 2. Получение профиля (аналог getUserInfoRequest)
  Future<User> getUserInfo() async {
    final token = await _storageService.getAccessToken();
    
    if (token == null || token.isEmpty) {
      throw Exception('Токен не найден. Нужно авторизоваться.');
    }

    try {
      final response = await _dio.get(
        'https://papi.mrsu.ru/v1/User',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      return User.fromJson(response.data);
      
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Токен недействителен. Авторизуйтесь снова.');
      }
      throw Exception('Ошибка получения профиля: ${e.message}');
    }
  }
  // 3. Получение расписания (аналог fetchTimeTable)
  Future<List<ScheduleItem>> getSchedule(String date) async {
    final token = await _storageService.getAccessToken();

    try {
      final response = await _dio.get(
        'https://papi.mrsu.ru/v1/StudentTimeTable',
        queryParameters: {'date': date}, // Dio сам подставит ?date=...
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      // Ответ приходит как список объектов
      return ScheduleResponse.fromJsonList(response.data);
    } catch (e) {
      throw Exception('Ошибка загрузки расписания: $e');
    }
  }

  // 4. Получение списка дисциплин (семестра)
  Future<StudentSemester> getSemester() async {
    final token = await _storageService.getAccessToken();

    try {
      final response = await _dio.get(
        'https://papi.mrsu.ru/v1/StudentSemester',
        queryParameters: {'selector': 'current'},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      return StudentSemester.fromJson(response.data);
    } catch (e) {
      throw Exception('Ошибка загрузки дисциплин: $e');
    }
  }

  // 5. Получение рейтинг-плана по ID дисциплины
  Future<StudentRatingPlanResponse> getRatingPlan(int disciplineId) async {
    final token = await _storageService.getAccessToken();

    try {
      final response = await _dio.get(
        'https://papi.mrsu.ru/v1/StudentRatingPlan/',
        queryParameters: {'id': disciplineId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      return StudentRatingPlanResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Ошибка загрузки баллов: $e');
    }
  }
}

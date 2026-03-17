import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  
  User? _user;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Загружаем данные пользователя с сервера
  Future<void> _loadUserData() async {
    try {
      final user = await _apiService.getUserInfo();
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Логика выхода (Logout)
  Future<void> _logout() async {
    await _storageService.clearAll();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
    }
  }

  // Форматирование даты (простой вариант)
  String _formatDate(String? dateString) {
    if (dateString == null) return 'Нет данных';
    try {
      // Пример даты: 2003-05-12T00:00:00
      final date = DateTime.parse(dateString);
      return '${date.day}.${date.month}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Ошибка: $_errorMessage', textAlign: TextAlign.center),
            ElevatedButton(onPressed: _loadUserData, child: const Text('Повторить'))
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUserData, // Вызываем загрузку при свайпе
      color: Colors.blue,
      child: SingleChildScrollView(
        // Эта строчка ОЧЕНЬ важна. Без неё короткий экран не будет тянуться вниз!
        physics: const AlwaysScrollableScrollPhysics(), 
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            const SizedBox(height: 20),
            // Фото пользователя
            if (_user?.photo?.urlSmall != null)
              CachedNetworkImage(
                imageUrl: _user!.photo!.urlSmall,
                imageBuilder: (context, imageProvider) => CircleAvatar(
                  radius: 60,
                  backgroundImage: imageProvider,
                ),
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.person, size: 60),
              )
            else
              const CircleAvatar(radius: 60, child: Icon(Icons.person, size: 60)),
            
            const SizedBox(height: 20),
            
            // Информация
            Text(
              _user?.fio ?? 'Неизвестный',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text('ID студента: ${_user?.studentCod ?? "-"}'),
            Text('Дата рождения: ${_formatDate(_user?.birthDate)}'),
            
            const SizedBox(height: 40),
            
            // Кнопка выхода
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.exit_to_app, color: Colors.white),
                label: const Text('Выйти', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
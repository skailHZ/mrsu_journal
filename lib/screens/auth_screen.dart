import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'main_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Контроллеры для считывания текста (аналог binding.emailInput.text)
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  final ApiService _apiService = ApiService();
  bool _isLoading = false; // Переменная для показа кружка загрузки

  // Функция показа Toast (SnackBar во Flutter)
  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Аналог твоего performLogin()
  Future<void> _performLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Проверка ввода
    if (email.isEmpty || !email.contains('@')) {
      _showToast('Введите корректный email');
      return;
    }
    if (password.isEmpty) {
      _showToast('Введите пароль');
      return;
    }

    // 2. Блокируем кнопку и показываем загрузку
    setState(() {
      _isLoading = true;
    });

    // 3. Отправляем запрос
    try {
      await _apiService.login(email, password);
      
      // Если всё успешно, переходим на MainScreen и закрываем экран авторизации (аналог finish())
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } catch (e) {
      // Если ошибка (неверный пароль и т.д.), показываем пользователю
      _showToast(e.toString().replaceAll('Exception: ', ''));
    } finally {
      // Прячем загрузку
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea( // Защита от челок и закруглений экрана (аналог enableEdgeToEdge)
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Авторизация',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              // Поле Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              
              // Поле Пароль
              TextField(
                controller: _passwordController,
                obscureText: true, // Скрываем символы звездочками
                decoration: const InputDecoration(
                  labelText: 'Пароль',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 32),
              
              // Кнопка Войти
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _performLogin,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('ВОЙТИ', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
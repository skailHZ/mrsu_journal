import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // Для красивых иконок
import 'home_screen.dart';
import 'schedule_screen.dart';
import 'discipline_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Список наших экранов
  final List<Widget> _screens = [
    const HomeScreen(),      // 0: Профиль
    const ScheduleScreen(),  // 1: Расписание
    const DisciplineScreen() // 2: Дисциплины
  ];

  // Заголовки для AppBar
  final List<String> _titles = [
    'Профиль',
    'Расписание',
    'Дисциплины'
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
      ),
      body: _screens[_selectedIndex], // Показываем выбранный экран
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.home),
            label: 'Профиль',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: 'Расписание',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.book),
            label: 'Дисциплины',
          ),
        ],
      ),
    );
  }
}
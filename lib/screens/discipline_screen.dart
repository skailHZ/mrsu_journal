import 'package:flutter/material.dart';
import '../models/semester_model.dart';
import '../services/api_service.dart';
import 'rating_plan_screen.dart';

class DisciplineScreen extends StatefulWidget {
  const DisciplineScreen({super.key});

  @override
  State<DisciplineScreen> createState() => _DisciplineScreenState();
}

class _DisciplineScreenState extends State<DisciplineScreen> {
  final ApiService _apiService = ApiService();
  
  StudentSemester? _semesterData;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadDisciplines();
  }

  // Функция для превращения "Иванов Иван Иванович" в "Иванов И.И."
  String _formatTeacherName(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) {
      return '';
    }

    // Разбиваем строку по пробелам
    List<String> parts = fullName.trim().split(RegExp(r'\s+'));

    if (parts.length >= 3) {
      // Есть Фамилия, Имя и Отчество
      return '${parts[0]} ${parts[1][0]}.${parts[2][0]}.';
    } else if (parts.length == 2) {
      // Есть только Фамилия и Имя
      return '${parts[0]} ${parts[1][0]}.';
    }
    
    return fullName; // Если там одно слово, возвращаем как есть
  }

  Future<void> _loadDisciplines() async {
    try {
      final data = await _apiService.getSemester();
      if (mounted) {
        setState(() {
          _semesterData = data;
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
            const Text('Не удалось загрузить дисциплины'),
            ElevatedButton(onPressed: _loadDisciplines, child: const Text('Повторить'))
          ],
        ),
      );
    }

    // Собираем все дисциплины из всех зачетных книжек в один список
    // (Обычно зачетка одна, но структура API позволяет несколько)
    List<SemesterDiscipline> allDisciplines = [];
    if (_semesterData != null) {
      for (var book in _semesterData!.recordBooks) {
        allDisciplines.addAll(book.disciplines);
      }
    }

    if (allDisciplines.isEmpty) {
      return const Center(child: Text('Дисциплин в этом семестре нет'));
    }



    return RefreshIndicator(
      onRefresh: _loadDisciplines, // Вызываем загрузку при свайпе
      color: Colors.blue, // Цвет крутилки
      child: ListView.builder(
        // Обязательно добавляем физику скролла, чтобы свайп работал всегда
        physics: const AlwaysScrollableScrollPhysics(), 
        padding: const EdgeInsets.all(10),
        itemCount: allDisciplines.length,
        itemBuilder: (context, index) {
          final discipline = allDisciplines[index];
        
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(
              discipline.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                
                // Проверяем: если препод есть, показываем Фамилия И.О. синим цветом
                if (discipline.teacherName != null && discipline.teacherName!.isNotEmpty)
                  Text(
                    _formatTeacherName(discipline.teacherName),
                    style: TextStyle(
                      color: Colors.blue.shade700, 
                      fontWeight: FontWeight.w500,
                    ),
                  )
                // Если препода нет, пишем серым курсивом
                else
                  const Text(
                    'Преподаватель не назначен',
                    style: TextStyle(
                      color: Colors.grey, 
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                    ),
                  ),

                const SizedBox(height: 4),
                Text(
                  discipline.periodString, 
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Переход к рейтинг-плану
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RatingPlanScreen(
                    disciplineId: discipline.id,
                    title: discipline.title,
                  ),
                ),
              );
            },
          ),
        );
      }, // <-- Закрывает itemBuilder
    ), // <-- Не хватало закрывающей скобки для ListView.builder
    ); // <-- А это закрывает RefreshIndicator
  }
}
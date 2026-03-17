import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/schedule_model.dart';
import '../services/api_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ApiService _apiService = ApiService();
  
  // Дата
  DateTime _selectedDate = DateTime.now();
  late DateTime _startOfWeek;
  
  // Данные
  List<ScheduleItem> _schedule = [];
  bool _isLoading = false;
  
  // Подгруппа (по умолчанию 1)
  int _selectedSubgroup = 1;

  // Время пар (как у тебя в Kotlin)
  final List<String> _pairTimes = [
    "08:00 - 09:30", "09:45 - 11:15", "11:35 - 13:05",
    "13:20 - 14:50", "15:00 - 16:30", "16:40 - 18:10",
    "18:15 - 19:45"
  ];

  @override
  void initState() {
    super.initState();
    // Вычисляем понедельник текущей недели
    _startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    _loadSchedule();
  }

  // Форматируем дату для API (yyyy-MM-dd)
  String _formatDateApi(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _schedule = []; // Очищаем старое
    });

    try {
      final dateString = _formatDateApi(_selectedDate);
      final items = await _apiService.getSchedule(dateString);
      setState(() {
        _schedule = items;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Переключение недели
  void _changeWeek(int days) {
    setState(() {
      _startOfWeek = _startOfWeek.add(Duration(days: days));
      _selectedDate = _startOfWeek; // При смене недели выбираем понедельник
    });
    _loadSchedule();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Панель выбора дней недели
        _buildWeekSelector(),
        
        // 2. Переключатель подгрупп
        _buildSubgroupSelector(),
        
        const Divider(),

        // 3. Список пар
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildLessonsList(),
        ),
      ],
    );
  }

  // Виджет выбора недели и дней
  Widget _buildWeekSelector() {
    return Container(
      color: Colors.blue.shade50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // Кнопки влево/вправо для недели
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(onPressed: () => _changeWeek(-7), icon: const Icon(Icons.arrow_back_ios)),
              Text(
                "${_startOfWeek.day}.${_startOfWeek.month} - ${_startOfWeek.add(const Duration(days: 6)).day}.${_startOfWeek.add(const Duration(days: 6)).month}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(onPressed: () => _changeWeek(7), icon: const Icon(Icons.arrow_forward_ios)),
            ],
          ),
          const SizedBox(height: 5),
          // Дни недели (Пн, Вт, Ср...)
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final dayDate = _startOfWeek.add(Duration(days: index));
                final isSelected = dayDate.day == _selectedDate.day && dayDate.month == _selectedDate.month;
                final weekDays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = dayDate;
                    });
                    _loadSchedule();
                  },
                  child: Container(
                    width: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekDays[index],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          dayDate.day.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Виджет выбора подгруппы
  Widget _buildSubgroupSelector() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Подгруппа: '),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('1')),
              ButtonSegment(value: 2, label: Text('2')),
            ],
            selected: {_selectedSubgroup},
            onSelectionChanged: (Set<int> newSelection) {
              setState(() {
                _selectedSubgroup = newSelection.first;
              });
              // Перерисовываем список (без запроса к серверу, фильтрация локальная)
            },
          ),
        ],
      ),
    );
  }

  // Построение списка пар
  Widget _buildLessonsList() {
    // Извлекаем все уроки из всех блоков расписания
    List<Lesson> allLessons = [];
    for (var item in _schedule) {
      allLessons.addAll(item.timeTable.lessons);
    }
    
    // Если пусто
    if (allLessons.isEmpty) {
      return const Center(child: Text("Пар нет. Отдыхаем! 🎉", style: TextStyle(fontSize: 18)));
    }

    return ListView.builder(
      itemCount: allLessons.length,
      itemBuilder: (context, index) {
        final lesson = allLessons[index];
        // Фильтруем дисциплины по подгруппе (0 = общая, или совпадает с выбранной)
        final discipline = lesson.disciplines.firstWhere(
          (d) => d.subgroupNumber == 0 || d.subgroupNumber == _selectedSubgroup,
          orElse: () => Discipline(id: -1, title: '', subgroupNumber: -1), // Заглушка
        );

        // Если для этой подгруппы нет пары в это время - скрываем
        if (discipline.id == -1) return const SizedBox.shrink();

        final time = (lesson.number - 1 < _pairTimes.length) 
            ? _pairTimes[lesson.number - 1] 
            : "Пара ${lesson.number}";

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Время и номер пары
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(time, style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text("${lesson.number} пара", style: const TextStyle(fontSize: 12)),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                // Название предмета
                Text(
                  discipline.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                // Преподаватель и Аудитория
                Row(
                  children: [
                    if (discipline.teacher?.photo?.urlSmall != null)
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: discipline.teacher!.photo!.urlSmall,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => const Icon(Icons.person),
                        ),
                      )
                    else
                      const Icon(Icons.person, size: 40, color: Colors.grey),
                    
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(discipline.teacher?.fio ?? "Преподаватель не указан"),
                          const SizedBox(height: 2),
                          Text(
                            "Ауд. ${discipline.auditorium?.number ?? "?"} (${discipline.auditorium?.campusTitle ?? ""})",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
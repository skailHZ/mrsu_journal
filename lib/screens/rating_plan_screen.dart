import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Для открытия ссылок
import '../models/rating_plan_model.dart';
import '../services/api_service.dart';

class RatingPlanScreen extends StatefulWidget {
  final int disciplineId;
  final String title;

  const RatingPlanScreen({
    super.key,
    required this.disciplineId,
    required this.title,
  });

  @override
  State<RatingPlanScreen> createState() => _RatingPlanScreenState();
}

class _RatingPlanScreenState extends State<RatingPlanScreen> {
  final ApiService _apiService = ApiService();

  StudentRatingPlanResponse? _planData;
  bool _isLoading = true;
  String _errorMessage = '';
  double _totalScore = 0.0; // Общая сумма баллов

  @override
  void initState() {
    super.initState();
    _loadRatingPlan();
  }

  Future<void> _loadRatingPlan() async {
    try {
      final data = await _apiService.getRatingPlan(widget.disciplineId);
      
      // Считаем сумму баллов
      double sum = 0;
      for (var section in data.sections) {
        for (var dot in section.controlDots) {
          if (dot.mark != null) {
            sum += dot.mark!.ball;
          }
        }
      }

      if (mounted) {
        setState(() {
          _planData = data;
          _totalScore = sum;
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

  // Функция для открытия ссылки на отчет
  Future<void> _downloadFile(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть ссылку')),
        );
      }
    }
  }

  // Определение цвета в зависимости от количества баллов
  Color _getScoreColor(double score) {
    if (score >= 85) {
      return Colors.green; // Отлично (А/В)
    } else if (score >= 60) {
      return Colors.amber.shade700; // Хорошо/Удовл (С/D/E)
    } else {
      return Colors.redAccent; // Неудовл (FX/F)
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}.${date.month}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _buildBody(),
      // Нижняя панель с итоговым баллом
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -3), // Тень вверх
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Чтобы панель не заняла весь экран
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Итоговый балл",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "$_totalScore / 100",
                  style: TextStyle(
                    fontSize: 20, 
                    fontWeight: FontWeight.bold,
                    color: _getScoreColor(_totalScore), // Цвет зависит от баллов
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Сама полоска прогресса
            ClipRRect(
              borderRadius: BorderRadius.circular(10), // Закругленные края
              child: LinearProgressIndicator(
                value: _totalScore / 100.0, // Значение от 0.0 до 1.0
                minHeight: 12, // Толщина полоски
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(_getScoreColor(_totalScore)),
              ),
            ),
            const SizedBox(height: 6),
            // Подсказки (пороги оценок)
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("0", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text("60", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text("85", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text("100", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage));
    }

    if (_planData == null || _planData!.sections.isEmpty) {
      return const Center(child: Text("Нет данных о баллах"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _planData!.sections.length,
      itemBuilder: (context, index) {
        final section = _planData!.sections[index];
        
        // ExpansionTile - это раскрывающийся список (аккордеон)
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ExpansionTile(
            title: Text(
              section.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: true, // Раскрыть сразу все разделы
            children: section.controlDots.map((dot) {
              return _buildControlDotItem(dot);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildControlDotItem(ControlDot dot) {
    final hasMark = dot.mark != null;
    final hasReport = dot.report?.docFile?.url != null;

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(dot.title, style: const TextStyle(fontSize: 16)),
              ),
              // Баллы справа
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: hasMark ? Colors.green.shade100 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${dot.mark?.ball ?? 0} / ${dot.maxBall}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: hasMark ? Colors.green.shade800 : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Срок: ${_formatDate(dot.date)}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              // Ссылка на отчет (если есть)
              if (hasReport)
                TextButton.icon(
                  onPressed: () => _downloadFile(dot.report!.docFile!.url),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text("Скачать отчет"),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
              else
                const Text("Отчёта нет", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
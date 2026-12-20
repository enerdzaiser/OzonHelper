import 'package:flutter/material.dart';

class CarAcceptanceScreen extends StatefulWidget {
  const CarAcceptanceScreen({super.key});

  @override
  State<CarAcceptanceScreen> createState() => _CarAcceptanceScreenState();
}

class _CarAcceptanceScreenState extends State<CarAcceptanceScreen> {
  final Map<String, bool> _checks = {
    'Уровень топлива': false,
    'Пробег': false,
    'Документы (СТС, ОСАГО)': false,
    'Ключи и брелок': false,
    'Кузов (царапины, вмятины)': false,
    'Стёкла и зеркала': false,
    'Шины и давление': false,
    'Фары и поворотники': false,
    'Тормозная система': false,
    'Аптечка и огнетушитель': false,
    'Знак аварийной остановки': false,
    'Чистота салона': false,
    'Термосумка / оборудование': false,
  };

  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _fuelController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _mileageController.dispose();
    _fuelController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _checks.updateAll((key, value) => false);
      _mileageController.clear();
      _fuelController.clear();
      _noteController.clear();
    });
  }

  void _saveSummary() {
    final checked = _checks.values.where((v) => v).length;
    final total = _checks.length;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Итог приёмки'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Пройдено пунктов: $checked / $total',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Пробег: ${_mileageController.text.isEmpty ? "-" : "${_mileageController.text} км"}'),
              Text('Топливо: ${_fuelController.text.isEmpty ? "-" : _fuelController.text}'),
              if (_noteController.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Заметки:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_noteController.text),
              ],
              const SizedBox(height: 8),
              if (checked < total)
                const Text(
                  'Не все пункты проверены!',
                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Приёмка машины'),
        backgroundColor: const Color(0xFF005BFF),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Сбросить',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Общие данные',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _mileageController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Пробег (км)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.speed),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _fuelController,
            decoration: const InputDecoration(
              labelText: 'Уровень топлива (напр. 3/4)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.local_gas_station),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Чек-лист осмотра',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._checks.keys.map((key) => Card(
                margin: const EdgeInsets.only(bottom: 4),
                child: CheckboxListTile(
                  title: Text(key),
                  value: _checks[key],
                  onChanged: (value) {
                    setState(() => _checks[key] = value ?? false);
                  },
                  activeColor: const Color(0xFF005BFF),
                ),
              )),
          const SizedBox(height: 16),
          const Text('Заметки',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Царапины, вмятины, комментарии...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _saveSummary,
            icon: const Icon(Icons.check),
            label: const Text('Показать итог'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005BFF),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }
}
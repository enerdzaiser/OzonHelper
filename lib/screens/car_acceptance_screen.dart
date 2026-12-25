import 'package:material_ui/material_ui.dart';
import '../models/car_acceptance_model.dart';
import '../services/database_service.dart';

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

  List<CarAcceptanceModel> _history = [];
  bool _historyLoading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _fuelController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final items = await DatabaseService.instance.getCarAcceptances();
    if (!mounted) return;
    setState(() {
      _history = items;
      _historyLoading = false;
    });
  }

  void _reset() {
    setState(() {
      _checks.updateAll((key, value) => false);
      _mileageController.clear();
      _fuelController.clear();
      _noteController.clear();
    });
  }

  Future<void> _saveSummary() async {
    if (_saving) return;
    setState(() => _saving = true);

    final record = CarAcceptanceModel(
      mileage: _mileageController.text.trim(),
      fuelLevel: _fuelController.text.trim(),
      checks: Map<String, bool>.from(_checks),
      note: _noteController.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await DatabaseService.instance.insertCarAcceptance(record);
      await _loadHistory();
      if (!mounted) return;
      _showSummaryDialog(record);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось сохранить приёмку: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSummaryDialog(CarAcceptanceModel record) {
    final checked = record.passedCount;
    final total = record.totalCount;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Итог приёмки'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Сохранено в историю',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text('Пройдено пунктов: $checked / $total',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Пробег: ${record.mileage.isEmpty ? "-" : "${record.mileage} км"}',
              ),
              Text(
                'Топливо: ${record.fuelLevel.isEmpty ? "-" : record.fuelLevel}',
              ),
              if (record.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Заметки:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(record.note),
              ],
              const SizedBox(height: 8),
              if (checked < total)
                const Text(
                  'Не все пункты проверены!',
                  style: TextStyle(
                      color: Colors.orange, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHistory(CarAcceptanceModel item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить приёмку?'),
        content: Text(_formatDate(item.createdAt)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true && item.id != null) {
      await DatabaseService.instance.deleteCarAcceptance(item.id!);
      await _loadHistory();
    }
  }

  void _showDetails(CarAcceptanceModel item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Приёмка от ${_formatDate(item.createdAt)}'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Пройдено пунктов: ${item.passedCount} / ${item.totalCount}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Пробег: ${item.mileage.isEmpty ? "-" : "${item.mileage} км"}',
                ),
                Text(
                  'Топливо: ${item.fuelLevel.isEmpty ? "-" : item.fuelLevel}',
                ),
                const SizedBox(height: 12),
                ...item.checks.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          entry.value
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: entry.value ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(entry.key)),
                      ],
                    ),
                  ),
                ),
                if (item.note.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Заметки:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(item.note),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.'
        '${dt.month.toString().padLeft(2, '0')}.'
        '${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildHistorySection() {
    if (_historyLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'История пуста. Сохраните приёмку — запись появится здесь.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: _history.map((item) {
        final allChecked =
            item.totalCount > 0 && item.passedCount == item.totalCount;
        return Card(
          child: ListTile(
            leading: Icon(
              allChecked ? Icons.check_circle : Icons.error_outline,
              color: allChecked ? Colors.green : Colors.orange,
            ),
            title: Text(_formatDate(item.createdAt)),
            subtitle: Text(
              'Пройдено: ${item.passedCount} / ${item.totalCount}'
              '${item.mileage.isNotEmpty ? ' • ${item.mileage} км' : ''}'
              '${item.fuelLevel.isNotEmpty ? ' • ${item.fuelLevel}' : ''}',
            ),
            onTap: () => _showDetails(item),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Удалить',
              onPressed: () => _deleteHistory(item),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Приёмка машины'),
        backgroundColor: const Color(0xFF00695C),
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
                  activeColor: const Color(0xFF00695C),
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
            onPressed: _saving ? null : _saveSummary,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            label: const Text('Сохранить итог'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00695C),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 24),
          const Text('История приёмок',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildHistorySection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

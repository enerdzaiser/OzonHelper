import 'package:material_ui/material_ui.dart';
import '../models/fuel_history_model.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';

class FuelCalculatorScreen extends StatefulWidget {
  const FuelCalculatorScreen({super.key});

  @override
  State<FuelCalculatorScreen> createState() => _FuelCalculatorScreenState();
}

class _FuelCalculatorScreenState extends State<FuelCalculatorScreen> {
  final _initialMileage = TextEditingController();
  final _finalMileage = TextEditingController();
  final _fuelPresent = TextEditingController();
  final _addLiters = TextEditingController();
  final _consumption = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<double> _refuelings = [];

  List<FuelHistoryModel> _history = [];
  bool _historyLoading = true;
  int? _editingId;

  double? _distance;
  double? _tripLiters;
  double? _available;
  double? _balance; // available - tripLiters; + = запас, - = нужно долить

  @override
  void initState() {
    super.initState();
    _consumption.text = SettingsService.defaultFuelConsumption.toString();
    _loadConsumption();
    _loadHistory();
  }

  Future<void> _loadConsumption() async {
    final v = await SettingsService.getFuelConsumption();
    if (mounted && _editingId == null) {
      _consumption.text = v.toString();
    }
  }

  Future<void> _saveConsumption() async {
    final v = double.tryParse(_consumption.text.replaceAll(',', '.'));
    if (v != null && v > 0) {
      await SettingsService.setFuelConsumption(v);
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _historyLoading = true);
    final items = await DatabaseService.instance.getFuelHistory();
    if (mounted) {
      setState(() {
        _history = items;
        _historyLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _saveConsumption();
    _initialMileage.dispose();
    _finalMileage.dispose();
    _fuelPresent.dispose();
    _addLiters.dispose();
    _consumption.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  double get _sumRefuelings =>
      _refuelings.fold<double>(0, (a, b) => a + b);

  Future<void> _addRefueling() async {
    final ctrl = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Добавить заправку'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Литры',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.local_gas_station),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (v != null && v > 0) Navigator.pop(ctx, v);
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() => _refuelings.add(result));
    }
  }

  Future<void> _calculate() async {
    await _saveConsumption();
    if (!mounted) return;

    final init = double.tryParse(_initialMileage.text.replaceAll(',', '.'));
    final fin = double.tryParse(_finalMileage.text.replaceAll(',', '.'));
    final present =
        double.tryParse(_fuelPresent.text.replaceAll(',', '.')) ?? 0;
    final add = double.tryParse(_addLiters.text.replaceAll(',', '.')) ?? 0;
    final cons = double.tryParse(_consumption.text.replaceAll(',', '.'));

    if (init == null || fin == null || cons == null || cons <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните пробег и расход')),
      );
      return;
    }
    if (fin < init) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Конечный пробег меньше начального')),
      );
      return;
    }

    final distance = fin - init;
    final tripLiters = distance / 100 * cons;
    // Добавочные литры прибавляются к запасу топлива
    final available = present + _sumRefuelings + add;
    final balance = available - tripLiters; // + = запас, - = нужно долить

    setState(() {
      _distance = distance;
      _tripLiters = tripLiters;
      _available = available;
      _balance = balance;
    });

    final record = FuelHistoryModel(
      id: _editingId,
      initialMileage: init,
      finalMileage: fin,
      fuelPresent: present,
      addLiters: add,
      consumption: cons,
      refuelings: List<double>.from(_refuelings),
      distance: distance,
      tripLiters: tripLiters,
      available: available,
      balance: balance,
      createdAt: DateTime.now(),
    );

    if (_editingId != null) {
      await DatabaseService.instance.updateFuelHistory(record);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Запись истории обновлена')),
        );
      }
    } else {
      final newId = await DatabaseService.instance.insertFuelHistory(record);
      if (mounted && newId > 0) {
        _editingId = newId;
      }
    }
    _loadHistory();
  }

  void _loadFromHistory(FuelHistoryModel h) {
    setState(() {
      _editingId = h.id;
      _initialMileage.text = _trimNum(h.initialMileage);
      _finalMileage.text = _trimNum(h.finalMileage);
      _fuelPresent.text = _trimNum(h.fuelPresent);
      _addLiters.text = _trimNum(h.addLiters);
      _consumption.text = _trimNum(h.consumption);
      _refuelings
        ..clear()
        ..addAll(h.refuelings);
      _distance = h.distance;
      _tripLiters = h.tripLiters;
      _available = h.available;
      _balance = h.balance;
    });
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _trimNum(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  Future<void> _resetForm() async {
    final cons = await SettingsService.getFuelConsumption();
    if (!mounted) return;
    setState(() {
      _editingId = null;
      _initialMileage.clear();
      _finalMileage.clear();
      _fuelPresent.clear();
      _addLiters.clear();
      _consumption.text = cons.toString();
      _refuelings.clear();
      _distance = null;
      _tripLiters = null;
      _available = null;
      _balance = null;
    });
  }

  Future<void> _deleteHistory(FuelHistoryModel h) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: Text(
            '${h.distance.toStringAsFixed(1)} км, ${_balanceLabel(h.balance)}'),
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
    if (ok == true) {
      await DatabaseService.instance.deleteFuelHistory(h.id!);
      if (_editingId == h.id) {
        _resetForm();
      }
      _loadHistory();
    }
  }

  String _balanceLabel(double balance) => balance >= 0
      ? 'запас ${balance.toStringAsFixed(1)} л'
      : 'нужно долить ${balance.abs().toStringAsFixed(1)} л';

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.'
        '${dt.month.toString().padLeft(2, '0')}.'
        '${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор топлива'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Новый расчёт',
            onPressed: _resetForm,
          ),
        ],
      ),
      body: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.all(16),
        children: [
          if (_editingId != null) _buildEditingBanner(),
          _sectionTitle('Расход топлива'),
          TextField(
            controller: _consumption,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _saveConsumption(),
            decoration: const InputDecoration(
              labelText: 'Расход (л / 100 км)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.speed),
              helperText: 'Сохраняется автоматически',
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Пробег'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _initialMileage,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Начальный (км)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _finalMileage,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Конечный (км)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle('Топливо'),
          TextField(
            controller: _fuelPresent,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Наличие в баке (л)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.local_gas_station),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addLiters,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Добавочные литры (к запасу)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.add_circle_outline),
              helperText: 'Прибавляются к запасу топлива',
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(
                _refuelings.isEmpty
                    ? 'Заправки'
                    : 'Заправки (${_refuelings.length}, ${_sumRefuelings.toStringAsFixed(1)} л)',
              ),
              TextButton.icon(
                onPressed: _addRefueling,
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
          if (_refuelings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Заправок пока нет',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...List.generate(_refuelings.length, (i) {
              return Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.local_gas_station,
                      color: Color(0xFF00695C)),
                  title: Text('${_refuelings[i].toStringAsFixed(1)} л'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => setState(() => _refuelings.removeAt(i)),
                  ),
                ),
              );
            }),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate),
            label: const Text('Рассчитать'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00695C),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 16),
          if (_balance != null) _buildResultCard(),
          const SizedBox(height: 24),
          _sectionTitle('История расчётов'),
          _buildHistorySection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildEditingBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00695C)),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit, color: Color(0xFF00695C)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Редактирование записи',
              style: TextStyle(
                  color: Color(0xFF00695C), fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: _resetForm,
            child: const Text('Новый расчёт'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    final isPositive = _balance! >= 0;
    return Card(
      elevation: 4,
      color: isPositive ? Colors.green.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Результат',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _row('Дистанция', '${_distance!.toStringAsFixed(1)} км'),
            _row('Расход на дистанцию',
                '${_tripLiters!.toStringAsFixed(2)} л'),
            _row('В наличии (бак + заправки + буфер)',
                '${_available!.toStringAsFixed(2)} л'),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isPositive ? 'Запас топлива' : 'Нужно долить',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_balance!.abs().toStringAsFixed(2)} л',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isPositive
                        ? Colors.green.shade700
                        : Colors.deepOrange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
          'История пуста. Произведите расчёт — запись появится здесь.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: _history.map((h) {
        final isPositive = h.balance >= 0;
        final isEditing = _editingId == h.id;
        return Card(
          color: isEditing ? Colors.teal.shade50 : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isEditing
                ? const BorderSide(color: Color(0xFF00695C), width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _loadFromHistory(h),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDate(h.createdAt),
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${h.distance.toStringAsFixed(1)} км • '
                          '${h.consumption.toStringAsFixed(1)} л/100км • '
                          '${h.fuelPresent.toStringAsFixed(1)} + '
                          '${h.refuelings.fold<double>(0, (a, b) => a + b).toStringAsFixed(1)} + '
                          '${h.addLiters.toStringAsFixed(1)} л',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              isPositive
                                  ? Icons.battery_full
                                  : Icons.battery_alert,
                              size: 18,
                              color:
                                  isPositive ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isPositive
                                  ? 'Запас: ${h.balance.toStringAsFixed(1)} л'
                                  : 'Нужно долить: ${h.balance.abs().toStringAsFixed(1)} л',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isPositive
                                    ? Colors.green.shade700
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Удалить',
                    onPressed: () => _deleteHistory(h),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
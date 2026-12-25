import 'package:material_ui/material_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Политика конфиденциальности'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Политика конфиденциальности приложения «Помощник авто курьера»',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Дата последней редакции: 25.12.2026'),
          const SizedBox(height: 16),
          _section(
            'Какие данные хранятся на устройстве',
            'Приложение хранит введённые пользователем данные только локально '
                'на устройстве: контакты (ФИО, телефон, тип, заметки), QR-коды, '
                'историю расчётов топлива, историю приёмок автомобиля и '
                'настройки (расход топлива).',
          ),
          _section(
            'Передача данных',
            'Приложение не передаёт данные разработчику, не отправляет их на '
                'серверы и не предоставляет третьим лицам. Реклама, аналитика '
                'и сетевые запросы в приложении отсутствуют.',
          ),
          _section(
            'Разрешения',
            'Камера и доступ к выбранным изображениям используются только для '
                'распознавания QR-кодов. Изображения обрабатываются на '
                'устройстве и никуда не отправляются.',
          ),
          _section(
            'Удаление данных',
            'Отдельные записи можно удалить внутри приложения. Полное удаление '
                'данных выполняется очисткой данных приложения или его '
                'удалением.',
          ),
          _section(
            'Резервное копирование',
            'Системное резервное копирование данных приложения отключено '
                '(android:allowBackup="false").',
          ),
          _section(
            'Контакты',
            'Разработчик: gagarinsk.\nE-mail: gagarinsk.inc@yandex.ru',
          ),
          _section(
            'Изменения политики',
            'Актуальная редакция политики публикуется в приложении и по '
                'публичной ссылке, указанной в карточке приложения в магазине.',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _section(String title, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }
}

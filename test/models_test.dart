import 'package:flutter_test/flutter_test.dart';
import 'package:courier_helper/models/account_model.dart';
import 'package:courier_helper/models/car_acceptance_model.dart';
import 'package:courier_helper/models/fuel_history_model.dart';
import 'package:courier_helper/models/qr_code_model.dart';

void main() {
  group('QrCodeModel', () {
    test('toMap/fromMap roundtrip', () {
      final createdAt = DateTime(2026, 1, 2, 3, 4, 5);
      final model = QrCodeModel(
        id: 7,
        name: 'Сетка склад 1',
        code: 'QR-123',
        createdAt: createdAt,
      );

      final restored = QrCodeModel.fromMap(model.toMap());

      expect(restored.id, 7);
      expect(restored.name, 'Сетка склад 1');
      expect(restored.code, 'QR-123');
      expect(restored.createdAt, createdAt);
    });
  });

  group('AccountModel', () {
    test('toMap/fromMap roundtrip', () {
      final model = AccountModel(
        id: 2,
        fullName: 'Иванов Иван',
        phone: '+79990001122',
        type: 'ИП',
        note: 'Курьер',
      );

      final restored = AccountModel.fromMap(model.toMap());

      expect(restored.id, 2);
      expect(restored.fullName, 'Иванов Иван');
      expect(restored.phone, '+79990001122');
      expect(restored.type, 'ИП');
      expect(restored.note, 'Курьер');
    });

    test('fromMap uses empty note when value is missing', () {
      final restored = AccountModel.fromMap({
        'id': 1,
        'fullName': 'Петров Пётр',
        'phone': '+79990000000',
        'type': 'СМЗ',
        'note': null,
      });

      expect(restored.note, '');
    });
  });

  group('FuelHistoryModel', () {
    test('toMap/fromMap roundtrip with refuelings', () {
      final createdAt = DateTime(2026, 5, 6, 7, 8, 9);
      final model = FuelHistoryModel(
        id: 3,
        initialMileage: 1000,
        finalMileage: 1250.5,
        fuelPresent: 20,
        addLiters: 10.5,
        consumption: 17.1,
        refuelings: const [15.5, 20.0],
        distance: 250.5,
        tripLiters: 42.8355,
        available: 46.0,
        balance: 3.1645,
        createdAt: createdAt,
      );

      final restored = FuelHistoryModel.fromMap(model.toMap());

      expect(restored.id, 3);
      expect(restored.initialMileage, 1000);
      expect(restored.finalMileage, 1250.5);
      expect(restored.refuelings, [15.5, 20.0]);
      expect(restored.distance, 250.5);
      expect(restored.balance, 3.1645);
      expect(restored.createdAt, createdAt);
    });
  });

  group('CarAcceptanceModel', () {
    test('toMap/fromMap roundtrip and counters', () {
      final createdAt = DateTime(2026, 7, 8, 9, 10, 11);
      final model = CarAcceptanceModel(
        id: 4,
        mileage: '1200',
        fuelLevel: '3/4',
        checks: const {
          'Пробег': true,
          'Шины и давление': false,
          'Документы (СТС, ОСАГО)': true,
        },
        note: 'Царапина на бампере',
        createdAt: createdAt,
      );

      final restored = CarAcceptanceModel.fromMap(model.toMap());

      expect(restored.id, 4);
      expect(restored.mileage, '1200');
      expect(restored.fuelLevel, '3/4');
      expect(restored.checks, model.checks);
      expect(restored.note, 'Царапина на бампере');
      expect(restored.createdAt, createdAt);
      expect(restored.passedCount, 2);
      expect(restored.totalCount, 3);
    });

    test('fromMap tolerates empty or missing checks', () {
      final restored = CarAcceptanceModel.fromMap({
        'id': 1,
        'mileage': '',
        'fuelLevel': '',
        'checks': '',
        'note': null,
        'createdAt': '2026-01-02T03:04:05.000',
      });

      expect(restored.checks, isEmpty);
      expect(restored.passedCount, 0);
      expect(restored.totalCount, 0);
      expect(restored.note, '');
    });
  });
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pg_app/core/services/quotes/quote_service.dart';
import 'package:pg_app/core/utils/validators.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';

void main() {
  group('AppValidators', () {
    test('validates email addresses correctly', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('invalid-email'), isNotNull);
      expect(AppValidators.email('student@example.com'), isNull);
    });

    test('validates 10-digit phone numbers correctly', () {
      expect(AppValidators.phone10Digits(''), isNotNull);
      expect(AppValidators.phone10Digits('12345'), isNotNull);
      expect(AppValidators.phone10Digits('9876543210'), isNull);
    });
  });

  group('PGModel', () {
    test('formats rent range and serializes cleanly', () {
      final pg = PGModel(
        id: 'pg-1',
        ownerId: 'owner-1',
        name: 'Sri Sai PG',
        contactPhone: '9876543210',
        ownerEmail: 'owner@example.com',
        address: 'Pallavaram, Chennai',
        area: 'Pallavaram',
        latitude: 12.9675,
        longitude: 80.1491,
        description: 'Clean hostel near railway station',
        minRent: 8000,
        maxRent: 10000,
        gender: 'Boys',
        sharing: const ['2 Sharing', '3 Sharing'],
        ac: true,
        food: true,
        features: const ['WiFi', 'Washing Machine'],
        photos: const [],
        favouriteCount: 4,
        createdAt: DateTime(2026, 12, 7),
      );

      expect(pg.rentRangeLabel, 'Rs. 8,000 - Rs. 10,000');

      final map = pg.toMap();
      final decoded = PGModel.fromMap('pg-1', map);
      expect(decoded.name, 'Sri Sai PG');
      expect(decoded.minRent, 8000);
      expect(decoded.maxRent, 10000);
      expect(decoded.favouriteCount, 4);
      expect(decoded.ac, isTrue);
      expect(decoded.food, isTrue);
    });

    test('supports legacy single rent field gracefully', () {
      final legacy = PGModel.fromMap('pg-2', {
        'name': 'Legacy PG',
        'rent': 7500,
        'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
      });
      expect(legacy.minRent, 7500);
      expect(legacy.maxRent, 7500);
      expect(legacy.rentRangeLabel, 'Rs. 7,500');
    });
  });

  group('UserModel', () {
    test('round-trips student and employee fields', () {
      final student = UserModel(
        uid: 'u1',
        name: 'Aarav',
        email: 'aarav@example.com',
        role: 'user',
        phone: '9876543210',
        address: 'Chennai',
        dob: DateTime(2004, 5, 10),
        gender: 'Male',
        occupation: 'Studying',
        collegeName: 'Anna University',
        course: 'B.E. CSE',
        yearOfStudy: '3rd Year',
        favouritePgIds: const ['pg-1'],
      );

      final decoded = UserModel.fromMap('u1', student.toMap());
      expect(decoded.occupation, 'Studying');
      expect(decoded.collegeName, 'Anna University');
      expect(decoded.favouritePgIds, ['pg-1']);
    });
  });

  group('QuoteService', () {
    test('returns deterministic quote for a given date', () {
      final date = DateTime(2026, 12, 7);
      final q1 = QuoteService.getDailyQuote(date);
      final q2 = QuoteService.getDailyQuote(date);
      expect(q1.quote, q2.quote);
      expect(q1.quote.isNotEmpty, isTrue);
      expect(q1.author.isNotEmpty, isTrue);
    });
  });

  group('CompareCubit', () {
    test('toggles PGs cleanly for comparison', () {
      final cubit = CompareCubit();
      final pg = PGModel(
        id: 'pg-1',
        ownerId: 'o1',
        name: 'PG 1',
        contactPhone: '9876543210',
        ownerEmail: 'o@example.com',
        address: 'Chennai',
        area: 'Chennai',
        description: '',
        minRent: 7000,
        maxRent: 9000,
        gender: 'Unisex',
        sharing: const ['2 Sharing'],
        ac: false,
        food: true,
        features: const ['WiFi'],
        photos: const [],
        createdAt: DateTime.now(),
      );

      cubit.toggle(pg);
      expect(cubit.isSelected('pg-1'), isTrue);
      cubit.toggle(pg);
      expect(cubit.isSelected('pg-1'), isFalse);
      cubit.close();
    });
  });
}

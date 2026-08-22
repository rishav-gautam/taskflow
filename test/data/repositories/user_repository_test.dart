import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/repositories/user_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart';

void main() {
  late MockDataSourceImpl dataSource;
  late UserRepositoryImpl userRepository;
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  setUp(() async {
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
    );
    await dataSource.initialize();
    userRepository = UserRepositoryImpl(dataSource);
  });

  group('UserRepositoryImpl tests', () {
    test('getUserById returns valid User entity or throws NotFoundException', () async {
      final user = await userRepository.getUserById('user_001');
      expect(user.id, equals('user_001'));
      expect(user.name, equals('Ava Thompson'));

      expect(
        () => userRepository.getUserById('non_existent'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('getOrganizationMembers returns joined users list scoped by orgId', () async {
      // Nimbus org_a1b2c3 has Ava, Marcus, Priya in mock data
      final nimbusMembers = await userRepository.getOrganizationMembers('org_a1b2c3');
      expect(nimbusMembers.length, equals(3));
      final ids = nimbusMembers.map((u) => u.id).toSet();
      expect(ids.contains('user_001'), isTrue);
      expect(ids.contains('user_002'), isTrue);
      expect(ids.contains('user_003'), isTrue);
      expect(ids.contains('user_004'), isFalse); // Daniel belongs to Harborlight
    });

    test('getMemberRole returns role or throws NotFoundException', () async {
      // Ava Thomson in Nimbus is org_admin
      final roleAva = await userRepository.getMemberRole('org_a1b2c3', 'user_001');
      expect(roleAva, equals(UserRole.orgAdmin));

      // Marcus Lee in Nimbus is member
      final roleMarcus = await userRepository.getMemberRole('org_a1b2c3', 'user_002');
      expect(roleMarcus, equals(UserRole.member));

      // Cross-org or non-existent lookup throws NotFoundException
      expect(
        () => userRepository.getMemberRole('org_d4e5f6', 'user_001'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}

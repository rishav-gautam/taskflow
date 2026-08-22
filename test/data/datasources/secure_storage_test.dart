import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late SecureStorageImpl secureStorage;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    secureStorage = SecureStorageImpl(mockStorage);
  });

  group('SecureStorageImpl tests', () {
    test('saveAccessToken writes token and expiry date to storage', () async {
      final expiry = DateTime(2026, 8, 22, 12, 0, 0);
      when(() => mockStorage.write(key: 'access_token', value: 'token123'))
          .thenAnswer((_) async => {});
      when(() => mockStorage.write(key: 'access_token_expires_at', value: expiry.toIso8601String()))
          .thenAnswer((_) async => {});

      await secureStorage.saveAccessToken('token123', expiry);

      verify(() => mockStorage.write(key: 'access_token', value: 'token123')).called(1);
      verify(() => mockStorage.write(key: 'access_token_expires_at', value: expiry.toIso8601String())).called(1);
    });

    test('getAccessToken reads from storage', () async {
      when(() => mockStorage.read(key: 'access_token')).thenAnswer((_) async => 'token123');

      final token = await secureStorage.getAccessToken();

      expect(token, equals('token123'));
      verify(() => mockStorage.read(key: 'access_token')).called(1);
    });

    test('getAccessTokenExpiresAt returns parsed DateTime', () async {
      final expiry = DateTime(2026, 8, 22, 12, 0, 0);
      when(() => mockStorage.read(key: 'access_token_expires_at'))
          .thenAnswer((_) async => expiry.toIso8601String());

      final date = await secureStorage.getAccessTokenExpiresAt();

      expect(date, equals(expiry));
      verify(() => mockStorage.read(key: 'access_token_expires_at')).called(1);
    });

    test('getAccessTokenExpiresAt returns null if missing or invalid', () async {
      when(() => mockStorage.read(key: 'access_token_expires_at')).thenAnswer((_) async => null);

      var date = await secureStorage.getAccessTokenExpiresAt();
      expect(date, isNull);

      when(() => mockStorage.read(key: 'access_token_expires_at')).thenAnswer((_) async => 'invalid-date');
      date = await secureStorage.getAccessTokenExpiresAt();
      expect(date, isNull);
    });

    test('saveRefreshToken writes refresh token and expiry to storage', () async {
      final expiry = DateTime(2026, 8, 22, 12, 0, 0);
      when(() => mockStorage.write(key: 'refresh_token', value: 'refresh123'))
          .thenAnswer((_) async => {});
      when(() => mockStorage.write(key: 'refresh_token_expires_at', value: expiry.toIso8601String()))
          .thenAnswer((_) async => {});

      await secureStorage.saveRefreshToken('refresh123', expiry);

      verify(() => mockStorage.write(key: 'refresh_token', value: 'refresh123')).called(1);
      verify(() => mockStorage.write(key: 'refresh_token_expires_at', value: expiry.toIso8601String())).called(1);
    });

    test('getRefreshToken reads from storage', () async {
      when(() => mockStorage.read(key: 'refresh_token')).thenAnswer((_) async => 'refresh123');

      final token = await secureStorage.getRefreshToken();

      expect(token, equals('refresh123'));
      verify(() => mockStorage.read(key: 'refresh_token')).called(1);
    });

    test('getRefreshTokenExpiresAt returns parsed DateTime or null', () async {
      final expiry = DateTime(2026, 8, 22, 12, 0, 0);
      when(() => mockStorage.read(key: 'refresh_token_expires_at'))
          .thenAnswer((_) async => expiry.toIso8601String());

      final date = await secureStorage.getRefreshTokenExpiresAt();

      expect(date, equals(expiry));
      verify(() => mockStorage.read(key: 'refresh_token_expires_at')).called(1);
    });

    test('saveSessionMetadata writes userId, orgId, and role to storage', () async {
      when(() => mockStorage.write(key: 'user_id', value: 'u1')).thenAnswer((_) async => {});
      when(() => mockStorage.write(key: 'org_id', value: 'o1')).thenAnswer((_) async => {});
      when(() => mockStorage.write(key: 'role', value: 'org_admin')).thenAnswer((_) async => {});

      await secureStorage.saveSessionMetadata(
        userId: 'u1',
        orgId: 'o1',
        role: 'org_admin',
      );

      verify(() => mockStorage.write(key: 'user_id', value: 'u1')).called(1);
      verify(() => mockStorage.write(key: 'org_id', value: 'o1')).called(1);
      verify(() => mockStorage.write(key: 'role', value: 'org_admin')).called(1);
    });

    test('getSessionMetadata reads and returns populated map or null', () async {
      when(() => mockStorage.read(key: 'user_id')).thenAnswer((_) async => 'u1');
      when(() => mockStorage.read(key: 'org_id')).thenAnswer((_) async => 'o1');
      when(() => mockStorage.read(key: 'role')).thenAnswer((_) async => 'org_admin');

      final metadata = await secureStorage.getSessionMetadata();

      expect(metadata, equals({
        'user_id': 'u1',
        'org_id': 'o1',
        'role': 'org_admin',
      }));

      // If one value is missing, return null
      when(() => mockStorage.read(key: 'role')).thenAnswer((_) async => null);
      final incomplete = await secureStorage.getSessionMetadata();
      expect(incomplete, isNull);
    });

    test('clearSession deletes all keys from storage', () async {
      when(() => mockStorage.delete(key: any(named: 'key'))).thenAnswer((_) async => {});

      await secureStorage.clearSession();

      verify(() => mockStorage.delete(key: 'access_token')).called(1);
      verify(() => mockStorage.delete(key: 'access_token_expires_at')).called(1);
      verify(() => mockStorage.delete(key: 'refresh_token')).called(1);
      verify(() => mockStorage.delete(key: 'refresh_token_expires_at')).called(1);
      verify(() => mockStorage.delete(key: 'user_id')).called(1);
      verify(() => mockStorage.delete(key: 'org_id')).called(1);
      verify(() => mockStorage.delete(key: 'role')).called(1);
    });
  });
}

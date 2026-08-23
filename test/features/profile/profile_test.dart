import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/app/theme/theme_mode_provider.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/domain/entities/entities.dart' as domain;
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/profile/domain/user_profile.dart';
import 'package:taskflow/features/profile/presentation/profile_screen.dart';
import 'package:taskflow/features/profile/state/profile_notifier.dart';
import 'package:taskflow/features/profile/state/profile_state.dart';

class MockUserRepository extends Mock implements UserRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}
class MockMockDataSource extends Mock implements MockDataSource {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}

void main() {
  late MockUserRepository mockUserRepository;
  late MockSecureStorage mockSecureStorage;
  late MockMockDataSource mockDataSource;

  const testUser = domain.User(
    id: 'user_1',
    name: 'Sarah Connor',
    email: 'sarah@example.com',
    avatarUrl: 'https://example.com/avatar.jpg',
  );

  final testOrgModel = OrganizationModel(
    id: 'org_1',
    name: 'Resistance HQ',
    createdAt: DateTime(2025, 1, 1),
  );

  setUp(() {
    mockUserRepository = MockUserRepository();
    mockSecureStorage = MockSecureStorage();
    mockDataSource = MockMockDataSource();

    when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
      (_) async => {
        'user_id': 'user_1',
        'org_id': 'org_1',
        'role': 'org_admin',
      },
    );
    when(() => mockUserRepository.getUserById('user_1')).thenAnswer((_) async => testUser);
    when(() => mockDataSource.getOrganizations()).thenAnswer((_) async => [testOrgModel]);
    when(() => mockSecureStorage.getThemeMode()).thenAnswer((_) async => null);
    when(() => mockSecureStorage.saveThemeMode(any())).thenAnswer((_) async {});
  });

  group('42.01 — UserProfile Domain Entity Tests', () {
    test('initials extracts first letters from first and last name', () {
      const profile = UserProfile(
        id: 'u1',
        name: 'Sarah Connor',
        email: 'sarah@example.com',
        orgName: 'HQ',
        orgId: 'org_1',
        role: domain.UserRole.orgAdmin,
      );
      expect(profile.initials, equals('SC'));
      expect(profile.roleDisplayName, equals('Admin'));
    });

    test('initials handles single name', () {
      const profile = UserProfile(
        id: 'u1',
        name: 'Neo',
        email: 'neo@example.com',
        orgName: 'HQ',
        orgId: 'org_1',
        role: domain.UserRole.member,
      );
      expect(profile.initials, equals('N'));
      expect(profile.roleDisplayName, equals('Member'));
    });
  });

  group('42.04 — ThemeModeNotifier Tests', () {
    test('starts with system and updates properly', () {
      final notifier = ThemeModeNotifier(mockSecureStorage);
      expect(notifier.state, equals(ThemeMode.system));

      notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state, equals(ThemeMode.dark));

      notifier.setThemeMode(ThemeMode.light);
      expect(notifier.state, equals(ThemeMode.light));
    });
  });

  group('42.01 — ProfileNotifier Tests', () {
    test('loadProfile builds full UserProfile with organization and role', () async {
      final notifier = ProfileNotifier(
        userRepository: mockUserRepository,
        secureStorage: mockSecureStorage,
        mockDataSource: mockDataSource,
      );

      await notifier.loadProfile();

      expect(notifier.state, isA<ProfileStateSuccess>());
      final success = notifier.state as ProfileStateSuccess;
      expect(success.profile.name, equals('Sarah Connor'));
      expect(success.profile.email, equals('sarah@example.com'));
      expect(success.profile.orgName, equals('Resistance HQ'));
      expect(success.profile.role, equals(domain.UserRole.orgAdmin));
      expect(success.profile.roleDisplayName, equals('Admin'));
    });
  });

  group('42.01 to 42.04 — ProfileScreen Widget Tests', () {
    void setLargeViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget buildScreen(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfileScreen(),
        ),
      );
    }

    testWidgets('renders user details, organization, theme selector, and actions', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockUserRepository),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          mockDataSourceProvider.overrideWithValue(mockDataSource),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Profile & Settings'), findsOneWidget);
      expect(find.text('Sarah Connor'), findsOneWidget);
      expect(find.text('sarah@example.com'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Resistance HQ'), findsOneWidget);
      expect(find.text('Organization ID: org_1'), findsOneWidget);
      expect(find.byKey(const Key('theme_mode_segmented_button')), findsOneWidget);
      expect(find.byKey(const Key('profile_debug_settings_tile')), findsOneWidget);
      expect(find.byKey(const Key('profile_logout_button')), findsOneWidget);
    });

    testWidgets('theme selector switches active theme mode', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockUserRepository),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          mockDataSourceProvider.overrideWithValue(mockDataSource),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), equals(ThemeMode.system));

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), equals(ThemeMode.dark));
    });

    testWidgets('42.02 — logout button shows confirmation dialog and can be cancelled', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockUserRepository),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          mockDataSourceProvider.overrideWithValue(mockDataSource),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('logout_confirmation_dialog')), findsOneWidget);
      expect(find.text('Are you sure you want to log out of your account?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('logout_cancel_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('logout_confirmation_dialog')), findsNothing);
    });

    testWidgets('42.02 — confirming logout triggers AuthNotifier logout', (tester) async {
      setLargeViewport(tester);

      final mockLogout = MockLogoutUseCase();
      when(() => mockLogout.call()).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockUserRepository),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          logoutUseCaseProvider.overrideWithValue(mockLogout),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('logout_confirm_button')));
      await tester.pumpAndSettle();

      verify(() => mockLogout.call()).called(1);
    });
  });
}

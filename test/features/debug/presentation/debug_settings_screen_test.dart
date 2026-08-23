import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/connectivity_provider.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/debug/mock_scenario.dart';
import 'package:taskflow/debug/mock_scenario_controller.dart';
import 'package:taskflow/features/debug/presentation/debug_settings_screen.dart';

class MockMockDataSource extends Mock implements MockDataSource {}
class MockSecureStorage extends Mock implements SecureStorage {}
class MockLocalCacheDataSource extends Mock implements LocalCacheDataSource {}

void main() {
  late MockMockDataSource mockDataSource;
  late MockSecureStorage mockSecureStorage;
  late MockLocalCacheDataSource mockCache;

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    MockScenarioController.instance.reset();
    mockDataSource = MockMockDataSource();
    mockSecureStorage = MockSecureStorage();
    mockCache = MockLocalCacheDataSource();

    when(() => mockSecureStorage.saveAccessToken(any(), any())).thenAnswer((_) async {});
    when(() => mockCache.clear()).thenAnswer((_) async {});
    when(() => mockDataSource.reset()).thenAnswer((_) async {});
  });

  Widget buildScreen(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: DebugSettingsScreen(),
      ),
    );
  }

  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('39.03 — DebugSettingsScreen Widget Tests', () {
    testWidgets('renders all scenarios and control sections', (tester) async {
      setLargeViewport(tester);
      final container = ProviderContainer(
        overrides: [
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          cacheDataSourceProvider.overrideWithValue(mockCache),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Debug Settings'), findsOneWidget);
      expect(find.text('CONNECTIVITY'), findsOneWidget);
      expect(find.text('ERROR SCENARIOS'), findsOneWidget);
      expect(find.text('AUTHENTICATION TESTING'), findsOneWidget);
      expect(find.text('DATA MANAGEMENT'), findsOneWidget);

      expect(find.byKey(const Key('connectivity_switch_tile')), findsOneWidget);
      expect(find.byKey(const Key('scenario_normal')), findsOneWidget);
      expect(find.byKey(const Key('scenario_offline')), findsOneWidget);
      expect(find.byKey(const Key('scenario_404')), findsOneWidget);
      expect(find.byKey(const Key('scenario_timeout')), findsOneWidget);
      expect(find.byKey(const Key('scenario_validation')), findsOneWidget);
      expect(find.byKey(const Key('expire_token_tile')), findsOneWidget);
      expect(find.byKey(const Key('reset_mock_data_tile')), findsOneWidget);
    });

    testWidgets('changing scenario to 404 updates MockScenarioController', (tester) async {
      setLargeViewport(tester);
      final container = ProviderContainer(
        overrides: [
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          cacheDataSourceProvider.overrideWithValue(mockCache),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Radio<MockScenario>).at(2));
      await tester.pumpAndSettle();

      expect(MockScenarioController.instance.currentScenario, equals(MockScenario.error404));
      expect(find.text('Active Scenario: ERROR404'), findsOneWidget);
    });

    testWidgets('toggling connectivity switch updates online/offline state', (tester) async {
      setLargeViewport(tester);
      final container = ProviderContainer(
        overrides: [
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          cacheDataSourceProvider.overrideWithValue(mockCache),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(container.read(connectivityProvider), isTrue);

      await tester.tap(find.byKey(const Key('connectivity_switch_tile')));
      await tester.pumpAndSettle();

      expect(container.read(connectivityProvider), isFalse);
      expect(MockScenarioController.instance.currentScenario, equals(MockScenario.offline));
    });

    testWidgets('tapping Expire Access Token saves expired token and shows SnackBar', (tester) async {
      setLargeViewport(tester);
      final container = ProviderContainer(
        overrides: [
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          cacheDataSourceProvider.overrideWithValue(mockCache),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expire_token_tile')));
      await tester.pumpAndSettle();

      verify(() => mockSecureStorage.saveAccessToken('expired_access_token', any())).called(1);
      expect(find.text('Access token expired. Next request will trigger refresh.'), findsOneWidget);
    });

    testWidgets('tapping Reset Mock Data calls clear and reset then shows SnackBar', (tester) async {
      setLargeViewport(tester);
      final container = ProviderContainer(
        overrides: [
          mockDataSourceProvider.overrideWithValue(mockDataSource),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          cacheDataSourceProvider.overrideWithValue(mockCache),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('reset_mock_data_tile')));
      await tester.pumpAndSettle();

      verify(() => mockCache.clear()).called(1);
      verify(() => mockDataSource.reset()).called(1);
      expect(MockScenarioController.instance.currentScenario, equals(MockScenario.normal));
      expect(find.text('Mock data and local cache reset to factory defaults.'), findsOneWidget);
    });
  });
}

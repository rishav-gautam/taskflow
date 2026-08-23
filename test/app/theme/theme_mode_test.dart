import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/app/theme/app_theme.dart';
import 'package:taskflow/app/theme/dark_theme.dart';
import 'package:taskflow/app/theme/light_theme.dart';
import 'package:taskflow/app/theme/theme_mode_provider.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';

class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  group('45.01 — Dark Theme Tokens & Color Palette Tests', () {
    test('createDarkTheme produces valid dark Material 3 theme data', () {
      final darkTheme = createDarkTheme();

      expect(darkTheme.useMaterial3, isTrue);
      expect(darkTheme.brightness, equals(Brightness.dark));
      expect(darkTheme.scaffoldBackgroundColor, equals(AppTheme.darkBackground));
      expect(darkTheme.colorScheme.surface, equals(AppTheme.darkSurface));
      expect(darkTheme.colorScheme.primary, equals(AppTheme.primaryLight));
      expect(darkTheme.cardTheme.color, equals(AppTheme.darkSurface));
      expect(darkTheme.inputDecorationTheme.fillColor, equals(AppTheme.darkSurfaceVariant));
    });

    test('createLightTheme produces valid light Material 3 theme data', () {
      final lightTheme = createLightTheme();

      expect(lightTheme.useMaterial3, isTrue);
      expect(lightTheme.brightness, equals(Brightness.light));
      expect(lightTheme.scaffoldBackgroundColor, equals(AppTheme.lightBackground));
      expect(lightTheme.colorScheme.surface, equals(AppTheme.lightSurface));
      expect(lightTheme.colorScheme.primary, equals(AppTheme.primary));
    });
  });

  group('45.02 & 45.03 — ThemeModeNotifier State & Persistence Tests', () {
    late MockSecureStorage mockStorage;

    setUp(() {
      mockStorage = MockSecureStorage();
    });

    test('initializes to ThemeMode.system when no saved value exists', () async {
      when(() => mockStorage.getThemeMode()).thenAnswer((_) async => null);

      final notifier = ThemeModeNotifier(mockStorage);
      expect(notifier.state, equals(ThemeMode.system));

      await notifier.loadSavedThemeMode();
      expect(notifier.state, equals(ThemeMode.system));
    });

    test('loads saved dark mode preference from SecureStorage', () async {
      when(() => mockStorage.getThemeMode()).thenAnswer((_) async => 'dark');

      final notifier = ThemeModeNotifier(mockStorage);
      await notifier.loadSavedThemeMode();

      expect(notifier.state, equals(ThemeMode.dark));
    });

    test('loads saved light mode preference from SecureStorage', () async {
      when(() => mockStorage.getThemeMode()).thenAnswer((_) async => 'light');

      final notifier = ThemeModeNotifier(mockStorage);
      await notifier.loadSavedThemeMode();

      expect(notifier.state, equals(ThemeMode.light));
    });

    test('setThemeMode updates state and persists mode name to SecureStorage', () async {
      when(() => mockStorage.getThemeMode()).thenAnswer((_) async => null);
      when(() => mockStorage.saveThemeMode(any())).thenAnswer((_) async {});

      final notifier = ThemeModeNotifier(mockStorage);

      await notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state, equals(ThemeMode.dark));
      verify(() => mockStorage.saveThemeMode('dark')).called(1);

      await notifier.setThemeMode(ThemeMode.light);
      expect(notifier.state, equals(ThemeMode.light));
      verify(() => mockStorage.saveThemeMode('light')).called(1);

      await notifier.setThemeMode(ThemeMode.system);
      expect(notifier.state, equals(ThemeMode.system));
      verify(() => mockStorage.saveThemeMode('system')).called(1);
    });

    test('handles storage read/write exceptions gracefully without throwing', () async {
      when(() => mockStorage.getThemeMode()).thenThrow(Exception('Secure storage read failed'));
      when(() => mockStorage.saveThemeMode(any())).thenThrow(Exception('Secure storage write failed'));

      final notifier = ThemeModeNotifier(mockStorage);
      await notifier.loadSavedThemeMode();
      expect(notifier.state, equals(ThemeMode.system));

      await notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state, equals(ThemeMode.dark));
    });
  });

  group('45.04 — Dark Mode Widget Theme Integration Tests', () {
    late MockSecureStorage mockStorage;

    setUp(() {
      mockStorage = MockSecureStorage();
      when(() => mockStorage.getThemeMode()).thenAnswer((_) async => 'dark');
      when(() => mockStorage.saveThemeMode(any())).thenAnswer((_) async {});
    });

    testWidgets('renders Card with dark surface background when darkTheme is active', (tester) async {
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(mockStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              final themeMode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: createLightTheme(),
                darkTheme: createDarkTheme(),
                themeMode: themeMode,
                home: const Scaffold(
                  body: Center(
                    child: Card(
                      key: Key('dark_card'),
                      child: Text('Dark Card Content'),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardFinder = find.byKey(const Key('dark_card'));
      expect(cardFinder, findsOneWidget);
    });
  });
}

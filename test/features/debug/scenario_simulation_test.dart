import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/errors/app_exception.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/debug/mock_scenario.dart';
import 'package:taskflow/debug/mock_scenario_controller.dart';

void main() {
  late MockDataSourceImpl dataSource;
  late String rawJson;

  setUpAll(() {
    final file = File('mock-data.json');
    rawJson = file.readAsStringSync();
  });

  setUp(() async {
    MockScenarioController.instance.reset();
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
      scenarioController: MockScenarioController.instance,
    );
    await dataSource.initialize();
  });

  group('39.04 - 39.07 — Injected Scenario Simulation Tests', () {
    test('39.04 — 404 simulation throws NotFoundException on fetch', () async {
      MockScenarioController.instance.setScenario(MockScenario.error404);

      expect(
        () => dataSource.getProjects(),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('39.05 — Timeout simulation throws AppTimeoutException', () async {
      MockScenarioController.instance.setScenario(MockScenario.errorTimeout);

      expect(
        () => dataSource.getProjects(),
        throwsA(isA<AppTimeoutException>()),
      );
    });

    test('39.06 — Validation simulation throws ValidationException', () async {
      MockScenarioController.instance.setScenario(MockScenario.errorValidation);

      expect(
        () => dataSource.getProjects(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('offline simulation throws OfflineException', () async {
      MockScenarioController.instance.setScenario(MockScenario.offline);

      expect(
        () => dataSource.getProjects(),
        throwsA(isA<OfflineException>()),
      );
    });

    test('39.07 — Error recovery: resetting to normal allows operations to succeed', () async {
      MockScenarioController.instance.setScenario(MockScenario.error404);
      expect(() => dataSource.getProjects(), throwsA(isA<NotFoundException>()));

      // Recovery
      MockScenarioController.instance.reset();
      final projects = await dataSource.getProjects();
      expect(projects.isNotEmpty, isTrue);
    });
  });
}

import 'mock_scenario.dart';

class MockScenarioController {
  static final MockScenarioController instance = MockScenarioController._internal();

  MockScenarioController._internal();

  MockScenario currentScenario = MockScenario.normal;

  void reset() {
    currentScenario = MockScenario.normal;
  }
}

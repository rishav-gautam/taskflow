import 'package:flutter/foundation.dart';
import 'mock_scenario.dart';

class MockScenarioController extends ChangeNotifier {
  static final MockScenarioController instance = MockScenarioController._internal();

  MockScenarioController._internal();

  MockScenario _currentScenario = MockScenario.normal;

  MockScenario get currentScenario => _currentScenario;

  set currentScenario(MockScenario scenario) {
    if (_currentScenario != scenario) {
      _currentScenario = scenario;
      notifyListeners();
    }
  }

  void setScenario(MockScenario scenario) {
    currentScenario = scenario;
  }

  void reset() {
    currentScenario = MockScenario.normal;
  }
}

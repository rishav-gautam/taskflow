import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../debug/mock_scenario.dart';
import '../../debug/mock_scenario_controller.dart';

class ConnectivityNotifier extends StateNotifier<bool> {
  ConnectivityNotifier() : super(true);

  void setOnline(bool online) {
    state = online;
    if (!online) {
      MockScenarioController.instance.currentScenario = MockScenario.offline;
    } else if (MockScenarioController.instance.currentScenario == MockScenario.offline) {
      MockScenarioController.instance.currentScenario = MockScenario.normal;
    }
  }

  void toggle() {
    setOnline(!state);
  }
}

final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier();
});

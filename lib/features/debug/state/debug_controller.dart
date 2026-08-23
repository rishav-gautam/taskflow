import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/connectivity_provider.dart';
import '../../../core/di/providers.dart';
import '../../../data/datasources/local_cache_data_source.dart';
import '../../../data/datasources/mock_data_source.dart';
import '../../../data/datasources/secure_storage.dart';
import '../../../debug/mock_scenario.dart';
import '../../../debug/mock_scenario_controller.dart';
import 'debug_state.dart';

class DebugController extends StateNotifier<DebugState> {
  final Ref _ref;
  final MockDataSource _mockDataSource;
  final SecureStorage _secureStorage;
  final LocalCacheDataSource _localCache;

  DebugController(
    this._ref,
    this._mockDataSource,
    this._secureStorage,
    this._localCache,
  ) : super(
          DebugState(
            scenario: MockScenarioController.instance.currentScenario,
            isOnline: _ref.read(connectivityProvider),
          ),
        );

  void setScenario(MockScenario scenario) {
    if (scenario == MockScenario.offline) {
      _ref.read(connectivityProvider.notifier).setOnline(false);
      state = state.copyWith(scenario: scenario, isOnline: false);
    } else {
      _ref.read(connectivityProvider.notifier).setOnline(true);
      MockScenarioController.instance.setScenario(scenario);
      state = state.copyWith(scenario: scenario, isOnline: true);
    }
  }

  void setOnline(bool online) {
    _ref.read(connectivityProvider.notifier).setOnline(online);
    final scenario = online ? MockScenario.normal : MockScenario.offline;
    state = state.copyWith(isOnline: online, scenario: scenario);
  }

  Future<void> expireAccessToken() async {
    await _secureStorage.saveAccessToken(
      'expired_access_token',
      DateTime.now().subtract(const Duration(hours: 1)),
    );
  }

  Future<void> resetMockData() async {
    state = state.copyWith(isResetting: true);
    try {
      await _localCache.clear();
      await _mockDataSource.reset();
      MockScenarioController.instance.reset();
      _ref.read(connectivityProvider.notifier).setOnline(true);
      state = state.copyWith(
        scenario: MockScenario.normal,
        isOnline: true,
        isResetting: false,
      );
    } catch (_) {
      state = state.copyWith(isResetting: false);
    }
  }
}

final debugControllerProvider =
    StateNotifierProvider<DebugController, DebugState>((ref) {
  return DebugController(
    ref,
    ref.watch(mockDataSourceProvider),
    ref.watch(secureStorageProvider),
    ref.watch(cacheDataSourceProvider),
  );
});

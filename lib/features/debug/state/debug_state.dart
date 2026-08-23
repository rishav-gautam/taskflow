import 'package:equatable/equatable.dart';
import '../../../debug/mock_scenario.dart';

class DebugState extends Equatable {
  final MockScenario scenario;
  final bool isOnline;
  final bool isResetting;

  const DebugState({
    required this.scenario,
    required this.isOnline,
    this.isResetting = false,
  });

  DebugState copyWith({
    MockScenario? scenario,
    bool? isOnline,
    bool? isResetting,
  }) {
    return DebugState(
      scenario: scenario ?? this.scenario,
      isOnline: isOnline ?? this.isOnline,
      isResetting: isResetting ?? this.isResetting,
    );
  }

  @override
  List<Object?> get props => [scenario, isOnline, isResetting];
}

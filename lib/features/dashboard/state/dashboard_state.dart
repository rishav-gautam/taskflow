import '../domain/dashboard_summary.dart';

sealed class DashboardState {
  const DashboardState();

  const factory DashboardState.initial() = DashboardStateInitial;
  const factory DashboardState.loading() = DashboardStateLoading;
  const factory DashboardState.success(DashboardSummary summary) = DashboardStateSuccess;
  const factory DashboardState.refreshing(DashboardSummary summary) = DashboardStateRefreshing;
  const factory DashboardState.error(String message) = DashboardStateError;
}

final class DashboardStateInitial extends DashboardState {
  const DashboardStateInitial();
}

final class DashboardStateLoading extends DashboardState {
  const DashboardStateLoading();
}

final class DashboardStateSuccess extends DashboardState {
  final DashboardSummary summary;
  const DashboardStateSuccess(this.summary);
}

final class DashboardStateRefreshing extends DashboardState {
  final DashboardSummary summary;
  const DashboardStateRefreshing(this.summary);
}

final class DashboardStateError extends DashboardState {
  final String message;
  const DashboardStateError(this.message);
}

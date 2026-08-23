import '../domain/user_profile.dart';

sealed class ProfileState {
  const ProfileState();

  const factory ProfileState.initial() = ProfileStateInitial;
  const factory ProfileState.loading() = ProfileStateLoading;
  const factory ProfileState.success(UserProfile profile) = ProfileStateSuccess;
  const factory ProfileState.error(String message) = ProfileStateError;
}

final class ProfileStateInitial extends ProfileState {
  const ProfileStateInitial();
}

final class ProfileStateLoading extends ProfileState {
  const ProfileStateLoading();
}

final class ProfileStateSuccess extends ProfileState {
  final UserProfile profile;
  const ProfileStateSuccess(this.profile);
}

final class ProfileStateError extends ProfileState {
  final String message;
  const ProfileStateError(this.message);
}

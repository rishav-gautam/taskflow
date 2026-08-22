import '../repositories/auth_repository.dart';

class CheckSessionUseCase {
  final AuthRepository _repository;

  CheckSessionUseCase(this._repository);

  Future<bool> call() {
    return _repository.checkSession();
  }
}

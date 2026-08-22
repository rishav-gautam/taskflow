import '../entities/user.dart';
import '../repositories/user_repository.dart';

class GetOrganizationMembersUseCase {
  final UserRepository _repository;

  GetOrganizationMembersUseCase(this._repository);

  Future<List<User>> call(String orgId) {
    return _repository.getOrganizationMembers(orgId);
  }
}

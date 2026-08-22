import '../entities/entities.dart';

abstract interface class UserRepository {
  Future<User> getUserById(String id);
  Future<List<User>> getOrganizationMembers(String orgId);
  Future<UserRole> getMemberRole(String orgId, String userId);
}

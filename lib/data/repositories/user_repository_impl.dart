import '../../core/errors/app_exception.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/mock_data_source.dart';
import '../models/models.dart';

class UserRepositoryImpl implements UserRepository {
  final MockDataSource _dataSource;

  UserRepositoryImpl(this._dataSource);

  @override
  Future<User> getUserById(String id) async {
    final users = await _dataSource.getUsers();
    final match = users.cast<UserModel?>().firstWhere(
          (u) => u != null && u.id == id,
          orElse: () => null,
        );

    if (match == null) {
      throw NotFoundException(
        message: 'User with ID $id not found.',
        resourceType: 'User',
        resourceId: id,
      );
    }
    return match.toDomain();
  }

  @override
  Future<List<User>> getOrganizationMembers(String orgId) async {
    final members = await _dataSource.getOrgMembers();
    final users = await _dataSource.getUsers();

    // Find user IDs belonging to this orgId
    final orgUserIds = members
        .where((m) => m.orgId == orgId)
        .map((m) => m.userId)
        .toSet();

    // Map matched user models to domain entities
    return users
        .where((u) => orgUserIds.contains(u.id))
        .map((u) => u.toDomain())
        .toList();
  }

  @override
  Future<UserRole> getMemberRole(String orgId, String userId) async {
    final members = await _dataSource.getOrgMembers();
    final match = members.cast<OrgMemberModel?>().firstWhere(
          (m) => m != null && m.orgId == orgId && m.userId == userId,
          orElse: () => null,
        );

    if (match == null) {
      throw NotFoundException(
        message: 'Member relation for User $userId in Org $orgId not found.',
        resourceType: 'OrgMember',
        resourceId: '${orgId}_$userId',
      );
    }
    return match.role;
  }
}

import '../../data/datasources/secure_storage.dart';
import '../../domain/entities/enums.dart';
import '../errors/app_exception.dart';

class AuthorizationService {
  final SecureStorage _secureStorage;

  const AuthorizationService(this._secureStorage);

  /// Exposes the current user context (userId, orgId, role) from secure storage.
  Future<Map<String, String>> getCurrentUserContext() async {
    final metadata = await _secureStorage.getSessionMetadata();
    final userId = metadata?['user_id'];
    final orgId = metadata?['org_id'];
    final role = metadata?['role'];

    if (userId == null || orgId == null || role == null) {
      throw const AuthException(message: 'No active session found.');
    }

    return {
      'userId': userId,
      'orgId': orgId,
      'role': role,
    };
  }

  /// Admin Rule: Asserts that the current user has the org_admin role.
  Future<void> checkAdmin() async {
    final context = await getCurrentUserContext();
    final role = UserRole.fromJson(context['role']);
    if (!role.isAdmin) {
      throw const AuthorizationException(
        message: 'Only organization administrators are authorized to perform this operation.',
      );
    }
  }

  /// Project-Delete Rule: Only org_admin can delete projects within their organization.
  Future<void> checkProjectDelete(String projectOrgId) async {
    final context = await getCurrentUserContext();
    final role = UserRole.fromJson(context['role']);
    final userOrgId = context['orgId']!;

    if (!role.isAdmin) {
      throw const AuthorizationException(
        message: 'Only organization administrators can delete projects.',
      );
    }

    if (userOrgId != projectOrgId) {
      throw const AuthorizationException(
        message: 'Cannot delete projects belonging to another organization.',
      );
    }
  }

  /// Member-Management Rule: Only org_admin can manage members within their organization.
  Future<void> checkMemberManagement(String targetOrgId) async {
    final context = await getCurrentUserContext();
    final role = UserRole.fromJson(context['role']);
    final userOrgId = context['orgId']!;

    if (!role.isAdmin) {
      throw const AuthorizationException(
        message: 'Only organization administrators can manage members.',
      );
    }

    if (userOrgId != targetOrgId) {
      throw const AuthorizationException(
        message: 'Cannot manage members of another organization.',
      );
    }
  }

  /// Cross-Org Assignment Rule: Ensures the assignee belongs to the task project's organization.
  void checkCrossOrgAssignment({
    required String assigneeOrgId,
    required String projectOrgId,
  }) {
    if (assigneeOrgId != projectOrgId) {
      throw const AuthorizationException(
        message: 'Cannot assign users from a different organization.',
      );
    }
  }
}

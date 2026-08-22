import '../../core/auth/authorization_service.dart';
import '../entities/task.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/user_repository.dart';

class AssignTaskUseCase {
  final TaskRepository _taskRepository;
  final ProjectRepository _projectRepository;
  final UserRepository _userRepository;
  final AuthorizationService _authService;

  AssignTaskUseCase(
    this._taskRepository,
    this._projectRepository,
    this._userRepository,
    this._authService,
  );

  Future<Task> call(String taskId, String assigneeId) async {
    // 1. Fetch task details
    final task = await _taskRepository.getTaskById(taskId);

    // 2. Fetch project details to get its orgId scoping
    final project = await _projectRepository.getProjectById(task.projectId);

    // 3. Fetch organization members to assert cross-org boundaries
    final members = await _userRepository.getOrganizationMembers(project.orgId);
    final isMember = members.any((u) => u.id == assigneeId);

    // 4. Assert cross-organization rule check
    _authService.checkCrossOrgAssignment(
      assigneeOrgId: isMember ? project.orgId : 'invalid_or_different_org_id',
      projectOrgId: project.orgId,
    );

    return _taskRepository.assignTask(taskId, assigneeId);
  }
}

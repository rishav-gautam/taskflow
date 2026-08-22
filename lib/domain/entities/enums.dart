/// Task lifecycle status.
enum TaskStatus {
  todo('todo', 'To Do'),
  inProgress('in_progress', 'In Progress'),
  review('review', 'In Review'),
  done('done', 'Done');

  final String value;
  final String label;

  const TaskStatus(this.value, this.label);

  static TaskStatus fromJson(String? json) {
    if (json == null) return TaskStatus.todo;
    for (final status in TaskStatus.values) {
      if (status.value.toLowerCase() == json.toLowerCase() ||
          status.name.toLowerCase() == json.toLowerCase()) {
        return status;
      }
    }
    return TaskStatus.todo;
  }

  String toJson() => value;
}

/// Task priority levels.
enum TaskPriority {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High'),
  urgent('urgent', 'Urgent');

  final String value;
  final String label;

  const TaskPriority(this.value, this.label);

  static TaskPriority fromJson(String? json) {
    if (json == null) return TaskPriority.medium;
    for (final priority in TaskPriority.values) {
      if (priority.value.toLowerCase() == json.toLowerCase() ||
          priority.name.toLowerCase() == json.toLowerCase()) {
        return priority;
      }
    }
    return TaskPriority.medium;
  }

  String toJson() => value;
}

/// User roles within an organization.
enum UserRole {
  orgAdmin('org_admin', 'Admin'),
  member('member', 'Member');

  final String value;
  final String label;

  const UserRole(this.value, this.label);

  bool get isAdmin => this == UserRole.orgAdmin;

  static UserRole fromJson(String? json) {
    if (json == null) return UserRole.member;
    for (final role in UserRole.values) {
      if (role.value.toLowerCase() == json.toLowerCase() ||
          role.name.toLowerCase() == json.toLowerCase()) {
        return role;
      }
    }
    return UserRole.member;
  }

  String toJson() => value;
}

/// Project lifecycle status.
enum ProjectStatus {
  active('active', 'Active'),
  completed('completed', 'Completed'),
  archived('archived', 'Archived');

  final String value;
  final String label;

  const ProjectStatus(this.value, this.label);

  static ProjectStatus fromJson(String? json) {
    if (json == null) return ProjectStatus.active;
    for (final status in ProjectStatus.values) {
      if (status.value.toLowerCase() == json.toLowerCase() ||
          status.name.toLowerCase() == json.toLowerCase()) {
        return status;
      }
    }
    return ProjectStatus.active;
  }

  String toJson() => value;
}

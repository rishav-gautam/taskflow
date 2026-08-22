import '../entities/entities.dart';

abstract interface class TaskRepository {
  Future<List<Task>> getTasksByProject(String projectId);
  Future<Task> getTaskById(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<Task> updateTaskStatus(String taskId, TaskStatus status);
  Future<Task> updateTaskPriority(String taskId, TaskPriority priority);
  Future<Task> assignTask(String taskId, String assigneeId);
  Future<Task> unassignTask(String taskId);
  Future<List<Comment>> getCommentsForTask(String taskId);
}

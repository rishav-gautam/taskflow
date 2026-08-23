import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';

class DashboardSummary extends Equatable {
  final int projectCount;
  final int totalTaskCount;
  final int myTaskCount;
  final int completedTaskCount;
  final int overdueTaskCount;
  final List<Project> recentProjects;
  final List<Task> myTasks;
  final List<Task> overdueTasks;

  const DashboardSummary({
    required this.projectCount,
    required this.totalTaskCount,
    required this.myTaskCount,
    required this.completedTaskCount,
    required this.overdueTaskCount,
    required this.recentProjects,
    required this.myTasks,
    required this.overdueTasks,
  });

  @override
  List<Object?> get props => [
        projectCount,
        totalTaskCount,
        myTaskCount,
        completedTaskCount,
        overdueTaskCount,
        recentProjects,
        myTasks,
        overdueTasks,
      ];
}

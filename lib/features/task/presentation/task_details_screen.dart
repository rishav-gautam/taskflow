import 'package:flutter/material.dart';

class TaskDetailsScreen extends StatelessWidget {
  final String projectId;
  final String taskId;

  const TaskDetailsScreen({
    super.key,
    required this.projectId,
    required this.taskId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Task Details Screen: $taskId (Project: $projectId)'),
      ),
    );
  }
}

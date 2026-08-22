import 'package:flutter/material.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String id;

  const ProjectDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Project Details Screen: $id'),
      ),
    );
  }
}

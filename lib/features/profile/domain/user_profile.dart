import 'package:equatable/equatable.dart';
import '../../../domain/entities/enums.dart';

class UserProfile extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String orgName;
  final String orgId;
  final UserRole role;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.orgName,
    required this.orgId,
    required this.role,
  });

  String get initials {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().substring(0, 1).toUpperCase();
  }

  String get roleDisplayName => role == UserRole.orgAdmin ? 'Admin' : 'Member';

  @override
  List<Object?> get props => [id, name, email, avatarUrl, orgName, orgId, role];
}

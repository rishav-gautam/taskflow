import 'package:equatable/equatable.dart';
import 'enums.dart';

class OrgMember extends Equatable {
  final String orgId;
  final String userId;
  final UserRole role;

  const OrgMember({
    required this.orgId,
    required this.userId,
    required this.role,
  });

  @override
  List<Object?> get props => [orgId, userId, role];

  OrgMember copyWith({
    String? orgId,
    String? userId,
    UserRole? role,
  }) {
    return OrgMember(
      orgId: orgId ?? this.orgId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
    );
  }
}

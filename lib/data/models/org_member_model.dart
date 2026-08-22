import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/org_member.dart';

part 'org_member_model.freezed.dart';
part 'org_member_model.g.dart';

UserRole _roleFromJson(String json) => UserRole.fromJson(json);
String _roleToJson(UserRole role) => role.toJson();

@freezed
class OrgMemberModel with _$OrgMemberModel {
  const factory OrgMemberModel({
    @JsonKey(name: 'org_id') required String orgId,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(
      name: 'role',
      fromJson: _roleFromJson,
      toJson: _roleToJson,
    )
    required UserRole role,
  }) = _OrgMemberModel;

  const OrgMemberModel._();

  factory OrgMemberModel.fromJson(Map<String, dynamic> json) =>
      _$OrgMemberModelFromJson(json);

  OrgMember toDomain() => OrgMember(
        orgId: orgId,
        userId: userId,
        role: role,
      );

  factory OrgMemberModel.fromDomain(OrgMember domain) => OrgMemberModel(
        orgId: domain.orgId,
        userId: domain.userId,
        role: domain.role,
      );
}

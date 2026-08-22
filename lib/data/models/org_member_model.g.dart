// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'org_member_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OrgMemberModelImpl _$$OrgMemberModelImplFromJson(Map<String, dynamic> json) =>
    _$OrgMemberModelImpl(
      orgId: json['org_id'] as String,
      userId: json['user_id'] as String,
      role: _roleFromJson(json['role'] as String),
    );

Map<String, dynamic> _$$OrgMemberModelImplToJson(
  _$OrgMemberModelImpl instance,
) => <String, dynamic>{
  'org_id': instance.orgId,
  'user_id': instance.userId,
  'role': _roleToJson(instance.role),
};

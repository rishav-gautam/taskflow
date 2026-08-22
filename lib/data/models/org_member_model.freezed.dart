// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'org_member_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

OrgMemberModel _$OrgMemberModelFromJson(Map<String, dynamic> json) {
  return _OrgMemberModel.fromJson(json);
}

/// @nodoc
mixin _$OrgMemberModel {
  @JsonKey(name: 'org_id')
  String get orgId => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
  UserRole get role => throw _privateConstructorUsedError;

  /// Serializes this OrgMemberModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrgMemberModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrgMemberModelCopyWith<OrgMemberModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrgMemberModelCopyWith<$Res> {
  factory $OrgMemberModelCopyWith(
    OrgMemberModel value,
    $Res Function(OrgMemberModel) then,
  ) = _$OrgMemberModelCopyWithImpl<$Res, OrgMemberModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'org_id') String orgId,
    @JsonKey(name: 'user_id') String userId,
    @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
    UserRole role,
  });
}

/// @nodoc
class _$OrgMemberModelCopyWithImpl<$Res, $Val extends OrgMemberModel>
    implements $OrgMemberModelCopyWith<$Res> {
  _$OrgMemberModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrgMemberModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orgId = null,
    Object? userId = null,
    Object? role = null,
  }) {
    return _then(
      _value.copyWith(
            orgId: null == orgId
                ? _value.orgId
                : orgId // ignore: cast_nullable_to_non_nullable
                      as String,
            userId: null == userId
                ? _value.userId
                : userId // ignore: cast_nullable_to_non_nullable
                      as String,
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as UserRole,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$OrgMemberModelImplCopyWith<$Res>
    implements $OrgMemberModelCopyWith<$Res> {
  factory _$$OrgMemberModelImplCopyWith(
    _$OrgMemberModelImpl value,
    $Res Function(_$OrgMemberModelImpl) then,
  ) = __$$OrgMemberModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'org_id') String orgId,
    @JsonKey(name: 'user_id') String userId,
    @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
    UserRole role,
  });
}

/// @nodoc
class __$$OrgMemberModelImplCopyWithImpl<$Res>
    extends _$OrgMemberModelCopyWithImpl<$Res, _$OrgMemberModelImpl>
    implements _$$OrgMemberModelImplCopyWith<$Res> {
  __$$OrgMemberModelImplCopyWithImpl(
    _$OrgMemberModelImpl _value,
    $Res Function(_$OrgMemberModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OrgMemberModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orgId = null,
    Object? userId = null,
    Object? role = null,
  }) {
    return _then(
      _$OrgMemberModelImpl(
        orgId: null == orgId
            ? _value.orgId
            : orgId // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as UserRole,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$OrgMemberModelImpl extends _OrgMemberModel {
  const _$OrgMemberModelImpl({
    @JsonKey(name: 'org_id') required this.orgId,
    @JsonKey(name: 'user_id') required this.userId,
    @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
    required this.role,
  }) : super._();

  factory _$OrgMemberModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrgMemberModelImplFromJson(json);

  @override
  @JsonKey(name: 'org_id')
  final String orgId;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
  final UserRole role;

  @override
  String toString() {
    return 'OrgMemberModel(orgId: $orgId, userId: $userId, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrgMemberModelImpl &&
            (identical(other.orgId, orgId) || other.orgId == orgId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.role, role) || other.role == role));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, orgId, userId, role);

  /// Create a copy of OrgMemberModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrgMemberModelImplCopyWith<_$OrgMemberModelImpl> get copyWith =>
      __$$OrgMemberModelImplCopyWithImpl<_$OrgMemberModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$OrgMemberModelImplToJson(this);
  }
}

abstract class _OrgMemberModel extends OrgMemberModel {
  const factory _OrgMemberModel({
    @JsonKey(name: 'org_id') required final String orgId,
    @JsonKey(name: 'user_id') required final String userId,
    @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
    required final UserRole role,
  }) = _$OrgMemberModelImpl;
  const _OrgMemberModel._() : super._();

  factory _OrgMemberModel.fromJson(Map<String, dynamic> json) =
      _$OrgMemberModelImpl.fromJson;

  @override
  @JsonKey(name: 'org_id')
  String get orgId;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  @JsonKey(name: 'role', fromJson: _roleFromJson, toJson: _roleToJson)
  UserRole get role;

  /// Create a copy of OrgMemberModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrgMemberModelImplCopyWith<_$OrgMemberModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

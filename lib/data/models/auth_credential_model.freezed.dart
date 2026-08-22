// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_credential_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AuthCredentialModel _$AuthCredentialModelFromJson(Map<String, dynamic> json) {
  return _AuthCredentialModel.fromJson(json);
}

/// @nodoc
mixin _$AuthCredentialModel {
  String get email => throw _privateConstructorUsedError;
  String get password => throw _privateConstructorUsedError;

  /// Serializes this AuthCredentialModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthCredentialModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthCredentialModelCopyWith<AuthCredentialModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthCredentialModelCopyWith<$Res> {
  factory $AuthCredentialModelCopyWith(
    AuthCredentialModel value,
    $Res Function(AuthCredentialModel) then,
  ) = _$AuthCredentialModelCopyWithImpl<$Res, AuthCredentialModel>;
  @useResult
  $Res call({String email, String password});
}

/// @nodoc
class _$AuthCredentialModelCopyWithImpl<$Res, $Val extends AuthCredentialModel>
    implements $AuthCredentialModelCopyWith<$Res> {
  _$AuthCredentialModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthCredentialModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null, Object? password = null}) {
    return _then(
      _value.copyWith(
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            password: null == password
                ? _value.password
                : password // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AuthCredentialModelImplCopyWith<$Res>
    implements $AuthCredentialModelCopyWith<$Res> {
  factory _$$AuthCredentialModelImplCopyWith(
    _$AuthCredentialModelImpl value,
    $Res Function(_$AuthCredentialModelImpl) then,
  ) = __$$AuthCredentialModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String email, String password});
}

/// @nodoc
class __$$AuthCredentialModelImplCopyWithImpl<$Res>
    extends _$AuthCredentialModelCopyWithImpl<$Res, _$AuthCredentialModelImpl>
    implements _$$AuthCredentialModelImplCopyWith<$Res> {
  __$$AuthCredentialModelImplCopyWithImpl(
    _$AuthCredentialModelImpl _value,
    $Res Function(_$AuthCredentialModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthCredentialModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null, Object? password = null}) {
    return _then(
      _$AuthCredentialModelImpl(
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        password: null == password
            ? _value.password
            : password // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthCredentialModelImpl implements _AuthCredentialModel {
  const _$AuthCredentialModelImpl({
    required this.email,
    required this.password,
  });

  factory _$AuthCredentialModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthCredentialModelImplFromJson(json);

  @override
  final String email;
  @override
  final String password;

  @override
  String toString() {
    return 'AuthCredentialModel(email: $email, password: $password)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthCredentialModelImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, email, password);

  /// Create a copy of AuthCredentialModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthCredentialModelImplCopyWith<_$AuthCredentialModelImpl> get copyWith =>
      __$$AuthCredentialModelImplCopyWithImpl<_$AuthCredentialModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthCredentialModelImplToJson(this);
  }
}

abstract class _AuthCredentialModel implements AuthCredentialModel {
  const factory _AuthCredentialModel({
    required final String email,
    required final String password,
  }) = _$AuthCredentialModelImpl;

  factory _AuthCredentialModel.fromJson(Map<String, dynamic> json) =
      _$AuthCredentialModelImpl.fromJson;

  @override
  String get email;
  @override
  String get password;

  /// Create a copy of AuthCredentialModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthCredentialModelImplCopyWith<_$AuthCredentialModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

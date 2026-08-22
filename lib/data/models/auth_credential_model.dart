import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_credential_model.freezed.dart';
part 'auth_credential_model.g.dart';

@freezed
class AuthCredentialModel with _$AuthCredentialModel {
  const factory AuthCredentialModel({
    required String email,
    required String password,
  }) = _AuthCredentialModel;

  factory AuthCredentialModel.fromJson(Map<String, dynamic> json) =>
      _$AuthCredentialModelFromJson(json);
}

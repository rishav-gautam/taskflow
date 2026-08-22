import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
    required String email,
    @JsonKey(name: 'avatar_url') required String avatarUrl,
  }) = _UserModel;

  const UserModel._();

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  User toDomain() => User(
        id: id,
        name: name,
        email: email,
        avatarUrl: avatarUrl,
      );

  factory UserModel.fromDomain(User domain) => UserModel(
        id: domain.id,
        name: domain.name,
        email: domain.email,
        avatarUrl: domain.avatarUrl,
      );
}

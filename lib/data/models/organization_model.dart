import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/organization.dart';

part 'organization_model.freezed.dart';
part 'organization_model.g.dart';

@freezed
class OrganizationModel with _$OrganizationModel {
  const factory OrganizationModel({
    required String id,
    required String name,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _OrganizationModel;

  const OrganizationModel._();

  factory OrganizationModel.fromJson(Map<String, dynamic> json) =>
      _$OrganizationModelFromJson(json);

  Organization toDomain() => Organization(
        id: id,
        name: name,
        createdAt: createdAt,
      );

  factory OrganizationModel.fromDomain(Organization domain) =>
      OrganizationModel(
        id: domain.id,
        name: domain.name,
        createdAt: domain.createdAt,
      );
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'gym_model.freezed.dart';
part 'gym_model.g.dart';

@freezed
abstract class GymModel with _$GymModel {
  const factory GymModel({
    required int id,
    required String name,
    String? address,
    String? phone,
    String? email,
    String? logo,
    String? contactPerson,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _GymModel;

  factory GymModel.fromJson(Map<String, dynamic> json) =>
      _$GymModelFromJson(json);
}

import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

/// Categoria de um artigo.
///
/// Vem de `GET /api/Categories`. O nome é mostrado tal como vem da API.
@JsonSerializable()
class Category {
  const Category({
    required this.id,
    required this.name,
    this.description,
    this.thumbnail,
  });

  final int id;

  @JsonKey(defaultValue: '')
  final String name;

  final String? description;

  final String? thumbnail;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

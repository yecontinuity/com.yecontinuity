import 'package:json_annotation/json_annotation.dart';

part 'location_option.g.dart';

/// Cidade/região onde o artigo pode ser recolhido.
///
/// Vem de `GET /api/Locations`. O nome é mostrado tal como vem da API.
@JsonSerializable()
class LocationOption {
  const LocationOption({
    required this.id,
    required this.name,
    required this.country,
  });

  final int id;

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(defaultValue: '')
  final String country;

  factory LocationOption.fromJson(Map<String, dynamic> json) =>
      _$LocationOptionFromJson(json);

  Map<String, dynamic> toJson() => _$LocationOptionToJson(this);
}

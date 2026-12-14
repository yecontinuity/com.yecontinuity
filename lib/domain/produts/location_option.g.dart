// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LocationOption _$LocationOptionFromJson(Map<String, dynamic> json) =>
    LocationOption(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
    );

Map<String, dynamic> _$LocationOptionToJson(LocationOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'country': instance.country,
    };

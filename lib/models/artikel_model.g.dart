// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artikel_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Blog _$BlogFromJson(Map<String, dynamic> json) => Blog(
  id: json['id'] as String,
  title: json['title'] as String,
  date: json['date'] as String,
  image: json['image'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
);

Map<String, dynamic> _$BlogToJson(Blog instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'date': instance.date,
  'image': instance.image,
  'name': instance.name,
  'description': instance.description,
};

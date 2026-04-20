import 'package:json_annotation/json_annotation.dart';

part 'artikel_model.g.dart';

@JsonSerializable()
class Blog {
  final String id;
  final String title;
  final String date;
  final String image;
  final String name;
  final String description;

  Blog({
    required this.id,
    required this.title,
    required this.date,
    required this.image,
    required this.name,
    required this.description,
  });

  factory Blog.fromJson(Map<String, dynamic> json) => _$BlogFromJson(json);

  Map<String, dynamic> toJson() => _$BlogToJson(this);
}
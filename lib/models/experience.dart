import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio experience entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.categoryDisplay = '',
    this.thumbnail = '',
    this.startedAt = '',
    this.endedAt = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = const [],
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  @JsonKey(defaultValue: 'full-time')
  final String category;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  @JsonKey(defaultValue: '')
  final String startedAt;

  @JsonKey(defaultValue: '')
  final String endedAt;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  @JsonKey(includeToJson: false, defaultValue: <String>[])
  final List<String> starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}

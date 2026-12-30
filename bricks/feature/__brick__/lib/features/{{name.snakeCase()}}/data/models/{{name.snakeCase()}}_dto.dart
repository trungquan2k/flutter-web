import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}_entity.dart';

class {{name.pascalCase()}}Dto {
  const {{name.pascalCase()}}Dto({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory {{name.pascalCase()}}Dto.fromJson(Map<String, dynamic> json) {
    return {{name.pascalCase()}}Dto(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
      };

  {{name.pascalCase()}}Entity toEntity() => {{name.pascalCase()}}Entity(
        id: id,
        title: title,
      );
}

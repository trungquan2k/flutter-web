import 'package:equatable/equatable.dart';

class {{name.pascalCase()}}Entity extends Equatable {
  const {{name.pascalCase()}}Entity({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  @override
  List<Object?> get props => [id, title];
}

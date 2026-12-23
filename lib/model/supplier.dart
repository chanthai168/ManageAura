import 'package:uuid/uuid.dart';
class Supplier {
  late final String id;
  String name;
  String phone;
  String email;

  Supplier({
    required this.name,
    this.phone = '',
    this.email = '',
  }) {
    if (name.trim().isEmpty) throw ArgumentError('Supplier name cannot be empty');
    id = Uuid().v4();
  }

  @override
  String toString() => 'Supplier($id, $name)';
}

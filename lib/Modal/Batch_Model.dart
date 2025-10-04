class Batch {
  final String id;
  final String name;

  Batch({required this.id, required this.name});

  factory Batch.fromMap(String id, Map<String, dynamic> data) {
    return Batch(
      id: id,
      name: data['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name};
  }
}

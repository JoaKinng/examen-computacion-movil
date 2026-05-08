class Category {
  final int id;
  final String name;
  final String state;

  Category({
    required this.id,
    required this.name,
    required this.state,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.tryParse(json['category_id'].toString()) ?? 0,
      name: json['category_name']?.toString() ?? 'Sin nombre',
      state: json['category_state']?.toString() ?? 'Activa',
    );
  }
}
class Product {
  final int id;
  final String name;
  final int price;
  final String image;
  final String state;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.state,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(
            (json['product_id'] ?? json['productid'] ?? json['id'] ?? 0)
                .toString(),
          ) ??
          0,
      name: json['product_name']?.toString() ?? 'Sin nombre',
      price: int.tryParse(json['product_price'].toString()) ?? 0,
      image: json['product_image']?.toString() ??
          'https://emprendepyme.net/wp-content/uploads/2023/03/cualidades-producto-1200x900.jpg',
      state: json['product_state']?.toString() ?? 'Activo',
    );
  }
}
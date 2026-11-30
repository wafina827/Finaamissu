
class Product {
  final int id;
  final int categoryId;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? image;
  final int? totalSold;

  const Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.image,
    this.totalSold,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      categoryId: int.parse(json['category_id'].toString()),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: double.parse(json['price'].toString()),
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      image: json['image']?.toString(),
      totalSold: json['total_sold'] == null
          ? null
          : int.tryParse(json['total_sold'].toString()),
    );
  }
}

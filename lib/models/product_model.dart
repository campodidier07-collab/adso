class Product {
  final int? id;
  final String name;
  final String packageType; // Grano, Molido, Cápsulas, Drip bag
  final double price;
  final int stock;
  final String imageUrl;
  final String unit;

  Product({
    this.id,
    required this.name,
    required this.packageType,
    required this.price,
    required this.stock,
    this.imageUrl = '',
    this.unit = 'Unidades',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'package_type': packageType,
    'price': price,
    'stock': stock,
    'image_url': imageUrl,
    'unit': unit,
  };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'],
    name: map['name'],
    packageType: map['package_type'],
    price: map['price'] is int ? (map['price'] as int).toDouble() : map['price'],
    stock: map['stock'],
    imageUrl: map['image_url'] ?? '',
    unit: map['unit'] ?? 'Unidades',
  );
}
class Item {
  final String title;
  final String description;
  final String price;
  final String image;

  Item({
    required this.title,
    required this.description,
    required this.price,
    required this.image,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      title: json['title'],
      description: json['description'],
      price: json['price'].toString(),
      image: json['image'],
    );
  }
}

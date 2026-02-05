class Item {
  final String packageID;
  final String title;
  final String price;
  final String discountedPrice;
  final String image;
  final String productUrl;

  Item({
    required this.packageID,
    required this.title,
    required this.price,
    required this.discountedPrice,
    required this.image,
    required this.productUrl,
  });


  factory Item.fromMap(Map<String, String> map) {
    return Item(
      packageID : map['discount_package'] ?? '',
      title: map['name'] ?? '',
      price: map['price'] ?? '',
      discountedPrice: map['discounted_price'] ?? '',
      image: map['image_url'] ?? '',
      productUrl: map['product_url'] ?? '',
    );
  }
}

class Package {
  final String packageID;
  final String title;
  final List<Item> items;
  final String description;
  final String image;

  Package({
    required this.packageID,
    required this.title,
    required this.description,
    required this.image,
    required this.items,
});
  factory Package.fromMap({
    required Map<String, String> map,
    required List<Item> items,
  }) {
    return Package(
      packageID: map['id'] ?? '',
      title: map['package_title'] ?? '',
      description: map['description'] ?? '',
      image: map['image_url'] ?? '',
      items: items,
    );
  }
}
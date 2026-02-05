import '../models/item.dart';

Future<List<Item>> fetchItems() async {
  // simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return  [
    Item(
      title: 'Red Dress',
      description: 'Elegant summer dress',
      price: '35',
      image: 'https://via.placeholder.com/300',
    ),
    Item(
      title: 'Hand Bag',
      description: 'Leather women bag',
      price: '50',
      image: 'https://via.placeholder.com/300',
    ),
    Item(
      title: 'Shoes',
      description: 'Comfortable daily shoes',
      price: '40',
      image: 'https://via.placeholder.com/300',
    ),
  ];
}

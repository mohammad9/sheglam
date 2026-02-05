import 'package:flutter/material.dart';
import '../models/item.dart';
import '../widgets/griditemcard.dart';

class ItemGridScreen extends StatelessWidget {
  final Package parentItem;
  final List<Item> gridItems;
  final Function(String) openWeb;

  const ItemGridScreen({
    super.key,
    required this.parentItem,
    required this.gridItems,
    required this.openWeb,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(parentItem.title)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: gridItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 columns
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.7, // makes card taller
          ),
          itemBuilder: (context, index) {
            return GridItemCard(item: gridItems[index], openWeb: openWeb);
          },
        ),
      ),
    );
  }
}

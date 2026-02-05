import 'package:flutter/material.dart';
import '../models/item.dart';
import '../widgets/itemcard.dart';
import 'package:sheglam/item_service.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
      ),
      body: FutureBuilder<List<Item>>(
        future: fetchItems(),
        builder: (context, snapshot) {
          return switch (snapshot.connectionState) {
            ConnectionState.waiting =>
            const Center(child: CircularProgressIndicator()),

            _ when snapshot.hasError =>
            const Center(child: Text('Failed to load items')),

            _ => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: snapshot.data!.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return ItemCard(
                  item: snapshot.data![index],
                );
              },
            ),
          };
        },
      ),
    );
  }
}

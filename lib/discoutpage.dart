import 'package:flutter/material.dart';
import '../models/item.dart';
import '../widgets/packagecard.dart';
import 'package:sheglam/airtable_service.dart';

class ItemsScreen extends StatelessWidget {
  final Function(String) openWeb;
  ItemsScreen({required this.openWeb,super.key});
  final AirtableService service = AirtableService();
  late final Future<List<Package>> futurePackages = service.fetchDiscountedPackages();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
      ),
      body: FutureBuilder<List<Package>>(
        future: futurePackages,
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
                return PackageCard(
                  package: snapshot.data![index],
                  openWeb: openWeb,
                );
              },
            ),
          };
        },
      ),
    );
  }
}

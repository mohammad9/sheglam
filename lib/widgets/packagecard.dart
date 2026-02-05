import 'package:flutter/material.dart';
import '../../models/item.dart';
import 'package:sheglam/itemgridpage.dart';

class PackageCard extends StatelessWidget {
  final Package package;
  final VoidCallback? onTap;
  final Function(String) openWeb;

  const PackageCard({
    super.key,
    required this.package,
    this.onTap,
    required this.openWeb,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: (){
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemGridScreen(
                parentItem: package,
                gridItems: package.items, // or a filtered list per item
                openWeb: openWeb,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                height: 100,
                width: 100,
                child: Image.network(
                  package.image,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      package.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

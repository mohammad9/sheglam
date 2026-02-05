import 'package:flutter/material.dart';
import '../models/item.dart';

class GridItemCard extends StatelessWidget {
  final Item item;
  final Function(String) openWeb;

  const GridItemCard({super.key, required this.item, required this.openWeb});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
       onTap: (){
         openWeb(item.productUrl);
       },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image on top
          Expanded(
            child: Image.network(
              item.image,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const SizedBox(height: 4),
                Text(
                  "IQD ${item.price}",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

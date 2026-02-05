import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sheglam/models/item.dart';

class AirtableService {
  final String baseId = 'appg8ze1dqC5moQnR';
  final String tableName = 'app';
  final String apiToken =
      'patF6gzYHe2w3dZM0.ac7865be2efff75f0bde9cefcaf52e53af82526cbc7281ccbc9a770b6b433a67';
  final String packageTable = "discount_packages";
  final String itemsTable = "discount_items";

  // List<Package> mapPackagesWithItems(
  //     List<Map<String, String>> packages,
  //     List<Map<String, String>> items,
  //     ) {
  //   return packages.map((pkgMap) {
  //     final packageId = pkgMap['id'];
  //     print("Package ID:");
  //     print(packageId);
  //     print(items);
  //
  //     final packageItems = items
  //         .where((item) => item['discount_package']?.trim() == packageId?.trim())
  //         .map(Item.fromMap)
  //         .toList();
  //
  //     print("package Items inside map functtion:");
  //     print(packageItems[0].packageID);
  //
  //     return Package.fromMap(
  //       map: pkgMap,
  //       items: packageItems,
  //     );
  //   }).toList();
  // }
  List<Package> mapPackagesWithItems(
    List<Map<String, String>> packages,
    List<Map<String, String>> items,
  ) {
    final List<Package> result = [];

    for (final pkgMap in packages) {
      final String packageId = pkgMap['id'] ?? '';
      final List<Item> packageItems = [];

      for (final itemMap in items) {
        if ((itemMap['discount_package'] ?? '') == packageId) {
          packageItems.add(Item.fromMap(itemMap));
        }
      }

      result.add(
        Package.fromMap(
          map: pkgMap,
          items: packageItems,
        ),
      );
    }

    return result;
  }

  Future<List<Map<String, String>>> fetchRecords() async {
    final url = Uri.parse(
        'https://api.airtable.com/v0/$baseId/$tableName?sort[0][field]=Index&sort[0][direction]=desc');

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $apiToken'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List;

        final result = records.map<Map<String, String>>((r) {
          final fields = r['fields'];
          return {
            'Name': fields['Name'] ?? '',
            'Image': fields['Image'] ?? '',
          };
        }).toList();

        return result;
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      return throw Exception("Failed to load data: $e");
    }
  }

  Future<List<Package>> fetchDiscountedPackages() async {
    final package_url =
        Uri.parse('https://api.airtable.com/v0/$baseId/$packageTable');
    final items_url =
        Uri.parse('https://api.airtable.com/v0/$baseId/$itemsTable');

    List<Map<String, String>> packages;
    List<Map<String, String>> items;

    try {
      final response = await http.get(
        package_url,
        headers: {'Authorization': 'Bearer $apiToken'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List;

        final result = records.map<Map<String, String>>((r) {
          final fields = r['fields'];
          return {
            'package_title': fields['package_title'] ?? '',
            'image_url': fields['img_url'] ?? '',
            'id': fields['ID'].toString() ?? '',
          };
        }).toList();
        packages = result;
      } else {
        // throw Exception("Error: ${response.statusCode}");
        print("packages request failed.");
        return [];
      }
    } catch (e) {
      // return throw Exception("Failed to load data: $e");
      print("packages requestt throw err");
      return [];
    }

    try {
      final response = await http.get(
        items_url,
        headers: {'Authorization': 'Bearer $apiToken'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List;

        final result = records.map<Map<String, String>>((r) {
          final fields = r['fields'];
          return {
            'name': fields['Name'] ?? '',
            'image_url': fields['img_url'] ?? '',
            'discount_package': fields['discount_package'].toString() ?? '',
            'price': fields['price'].toString() ?? '',
            'discounted_price': fields['discounted_price'].toString() ?? '',
            'product_url' :fields['product_url'].toString() ??'',
          };
        }).toList();
        items = result;
      } else {
        // throw Exception("Error: ${response.statusCode}");
        print("Failled fetching records.");
        return [];
      }
    } catch (e) {
      // return throw Exception("Failed to load data: $e");
      print("Error");
      return [];
    }

    print(packages);
    print(items);

    return mapPackagesWithItems(packages, items);
  }
}

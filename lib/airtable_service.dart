import 'dart:convert';
import 'package:http/http.dart' as http;

class AirtableService {
  final String baseId = 'appg8ze1dqC5moQnR';
  final String tableName = 'app';
  final String apiToken = 'patF6gzYHe2w3dZM0.ac7865be2efff75f0bde9cefcaf52e53af82526cbc7281ccbc9a770b6b433a67';

  Future<String> fetchRecords() async {
    final url = Uri.parse('https://api.airtable.com/v0/$baseId/$tableName?sort[0][field]=Index&sort[0][direction]=desc');

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $apiToken'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List;

        final lines = records.reversed.map((r) {
          final fields = r['fields'];
          return fields['Name'] ?? ''; // adjust field name
        }).join('\n');

        return lines.isEmpty ? "No records found." : lines;
      } else {
        return "Error: ${response.statusCode}";
      }
    } catch (e) {
      return "Failed to load data: $e";
    }
  }
}

import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  final String title;
  final String url;
  final String description;
  final Function(String) openWeb;

  const InfoPage({
    required this.title,
    required this.url,
    required this.description,
    required this.openWeb,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(description,
              style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              openWeb(url); // switch to Web tab
              Navigator.pop(context); // close modal
            },
            child: const Text("باشر"),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

class TextPage extends StatelessWidget {
  final String title;
  final String content;

  const TextPage({required this.title, required this.content, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        // optional: explicitly add back button
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // go back to previous page
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          content,
          style: const TextStyle(fontSize: 18),
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}
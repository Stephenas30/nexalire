import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

class BookReaderPage extends StatelessWidget {
  final String pdfUrl;
  final String title;

  const BookReaderPage({
    super.key,
    required this.pdfUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.deepPurple,
      ),
      body: const PDF().cachedFromUrl(
        pdfUrl,
        placeholder: (progress) => Center(child: Text("$progress %")),
        errorWidget: (error) => Center(child: Text("Erreur: $error")),
      ),
    );
  }
}
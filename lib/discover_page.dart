import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'book_reader_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  List books = [];
  List categories = [];
  List filteredBooks = [];
  bool loading = true;
  String query = "";
  String selectedCategory = "";

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString('user_mode') ?? "free";

    // Récupérer catégories
    final catResponse = await http.get(
      Uri.parse('https://test.joel-stephanas.com/wp-json/nexalire/v1/categories'),
    );

    // Récupérer livres
    final bookResponse = await http.get(
      Uri.parse('https://test.joel-stephanas.com/wp-json/nexalire/v1/books?mode=$mode'),
    );

    if (catResponse.statusCode == 200 && bookResponse.statusCode == 200) {
      final catData = jsonDecode(catResponse.body);
      final bookData = jsonDecode(bookResponse.body);

      setState(() {
        categories = catData['categories'];
        books = bookData['books'];
        filteredBooks = books;
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  void searchBooks(String q) {
    setState(() {
      query = q.toLowerCase();
      filteredBooks = books.where((book) {
        final title = (book['title'] ?? "").toLowerCase();
        final matchesTitle = title.contains(query);

        if (selectedCategory.isNotEmpty) {
          final bookCats = (book['categories'] ?? []) as List;
          final matchesCategory = bookCats.any((cat) => cat['slug'] == selectedCategory);
          return matchesTitle && matchesCategory;
        }
        return matchesTitle;
      }).toList();
    });
  }

  void filterByCategory(String slug) {
    setState(() {
      selectedCategory = slug;
      filteredBooks = books.where((book) {
        final bookCats = (book['categories'] ?? []) as List;
        final title = (book['title'] ?? "").toLowerCase();
        final matchesTitle = title.contains(query);

        // Vérifier si au moins une catégorie a le slug demandé
        final matchesCategory = bookCats.any((cat) => cat['slug'] == slug);

        return matchesCategory && matchesTitle;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Rechercher un livre...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: searchBooks,
            ),
          ),

          // Liste horizontale des catégories
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    label: Text(cat['name']),
                    selected: selectedCategory == cat['slug'],
                    onSelected: (_) => filterByCategory(cat['slug']),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Grille des livres filtrés
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65,
              ),
              itemCount: filteredBooks.length,
              itemBuilder: (context, index) {
                final book = filteredBooks[index];
                final cover = book['cover'] ?? "";
                final title = book['title'] ?? "";
                final pdfUrl = book['pdf'] ?? "";

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: cover.isNotEmpty
                            ? ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(15)),
                                child: Image.network(
                                  cover,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.book,
                                    size: 50, color: Colors.deepPurple),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(35),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookReaderPage(
                                      pdfUrl: pdfUrl,
                                      title: title,
                                    ),
                                  ),
                                );
                              },
                              child: const Text("Lire"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
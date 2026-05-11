import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showWelcome = true;
  String _username = "Utilisateur";
  double _opacity = 1.0;

  late PageController _pageController;
  int _currentPage = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _loadUsername();

    // Fade out après 3 secondes
    Timer(const Duration(seconds: 3), () {
      setState(() {
        _opacity = 0.0;
      });
      // Attendre la fin de l’animation avant de retirer l’écran
      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          _showWelcome = false;
        });
        _startCarousel();
      });
    });

    _pageController = PageController(initialPage: 0);
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Utilisateur";
    });
  }

  void _startCarousel() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        _currentPage++;
        if (_currentPage > 2) _currentPage = 0;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _showWelcome
          ? AnimatedOpacity(
              opacity: _opacity,
              duration: const Duration(seconds: 1),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/bkg.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: const Color(0xCCc5a992), // overlay beige
                    ),
                  ),
                  Center(
                    child: Text(
                      "Salut $_username",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : PageView(
              controller: _pageController,
              children: [
                Image.asset('assets/carousel1.jpg', fit: BoxFit.cover),
                Image.asset('assets/carousel2.jpg', fit: BoxFit.cover),
                Image.asset('assets/carousel3.jpg', fit: BoxFit.cover),
              ],
            ),
    );
  }
}
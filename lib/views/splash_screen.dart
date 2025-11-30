import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
          const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Stack(
        children: [
          // Background decorative tiles
          ..._buildDecorativeTiles(),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Trophy Icon
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: 5,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.emoji_events,
                            size: 60,
                            color: Color(0xFFFFB300),
                          ),
                        ),
                        const SizedBox(height: 60),

                        // App Name
                        Text(
                          'TermGuessr',
                          style: GoogleFonts.paytoneOne(
                            fontSize: 48,
                            color: const Color(0xFF2C3E50),
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Word tiles display - First row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTile('G', const Color(0xFF4CAF50)),
                            _buildTile('U', const Color(0xFF4CAF50)),
                            _buildTile('E', const Color(0xFF4CAF50)),
                            _buildTile('S', const Color(0xFF4CAF50)),
                            _buildTile('S', const Color(0xFF4CAF50)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Word tiles display - Second row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTile('T', const Color(0xFF4CAF50)),
                            _buildTile('H', const Color(0xFF4CAF50)),
                            _buildTile('E', const Color(0xFF4CAF50)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Word tiles display - Third row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTile('W', const Color(0xFF4CAF50)),
                            _buildTile('O', const Color(0xFF4CAF50)),
                            _buildTile('R', const Color(0xFF4CAF50)),
                            _buildTile('D', const Color(0xFF4CAF50)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(String letter, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 42,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color == Colors.white
                ? const Color(0xFF2C3E50)
                : Colors.white,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDecorativeTiles() {
    final tiles = <Widget>[];
    final colors = [
      const Color(0xFFE91E63), // Pink
      const Color(0xFFFFB300), // Yellow
      const Color(0xFF2196F3), // Blue
      const Color(0xFF4CAF50), // Green
    ];

    final positions = [
      {'top': 20.0, 'left': 20.0, 'rotation': -15.0, 'letter': 'C'},
      {'top': 50.0, 'right': 30.0, 'rotation': 20.0, 'letter': 'E'},
      {'bottom': 200.0, 'left': 30.0, 'rotation': 10.0, 'letter': 'W'},
      {'bottom': 180.0, 'right': 40.0, 'rotation': -10.0, 'letter': 'S'},
      {'top': 300.0, 'left': 50.0, 'rotation': 25.0, 'letter': 'R'},
      {'top': 350.0, 'right': 60.0, 'rotation': -20.0, 'letter': 'J'},
      {'bottom': 100.0, 'left': 60.0, 'rotation': 15.0, 'letter': 'A'},
      {'bottom': 50.0, 'right': 80.0, 'rotation': -25.0, 'letter': 'O'},
      {'top': 150.0, 'left': 100.0, 'rotation': -5.0, 'letter': 'L'},
      {'bottom': 300.0, 'right': 100.0, 'rotation': 18.0, 'letter': 'B'},
    ];

    for (var i = 0; i < positions.length; i++) {
      final pos = positions[i];
      final color = colors[i % colors.length];

      tiles.add(
        Positioned(
          top: pos['top'] as double?,
          left: pos['left'] as double?,
          bottom: pos['bottom'] as double?,
          right: pos['right'] as double?,
          child: Transform.rotate(
            angle: (pos['rotation'] as double) * 3.14159 / 180,
            child: Container(
              width: 60,
              height: 70,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  pos['letter'] as String,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Add star decorations
    for (var i = 0; i < 8; i++) {
      tiles.add(
        Positioned(
          top: 100.0 + (i * 80),
          left: i.isEven ? 120.0 : null,
          right: i.isOdd ? 120.0 : null,
          child: Icon(
            Icons.star_rounded,
            size: 40,
            color: Colors.grey.shade300,
          ),
        ),
      );
    }

    return tiles;
  }
}
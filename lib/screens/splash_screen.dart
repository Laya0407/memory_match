// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onPlay;
  const SplashScreen({super.key, required this.onPlay});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final AnimationController _scaleCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scaleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    _fadeAnim  = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut),
    );

    _runAnim();
  }

  Future<void> _runAnim() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _fadeCtrl.forward();
    _scaleCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B6E), Color(0xFF1A237E), Color(0xFF283593)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Emoji grid preview
                ScaleTransition(
                  scale: _scaleAnim,
                  child: _buildEmojiGrid(),
                ),

                const SizedBox(height: 40),

                // Title
                const Text(
                  'Memory Match',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Find all the matching pairs!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFFADB5D6),
                    letterSpacing: 0.5,
                  ),
                ),

                const Spacer(flex: 3),

                // Play button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: widget.onPlay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C83FD),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 8,
                        shadowColor:
                            const Color(0xFF7C83FD).withOpacity(0.5),
                      ),
                      child: const Text(
                        '🎮  PLAY NOW',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const Text(
                  'CS5450 Mobile Programming — Lakehead University',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0x80ADB5D6),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiGrid() {
    // Show a mix of revealed and hidden programming cards as a preview
    final previewItems = [
      {'icon': Icons.android,        'color': const Color(0xFF3DDC84), 'revealed': true},
      {'icon': Icons.help_outline,   'color': const Color(0xFF5C6BC0), 'revealed': false},
      {'icon': Icons.developer_mode, 'color': const Color(0xFF54C5F8), 'revealed': true},
      {'icon': Icons.help_outline,   'color': const Color(0xFF42A5F5), 'revealed': false},
      {'icon': Icons.help_outline,   'color': const Color(0xFF26A69A), 'revealed': false},
      {'icon': Icons.bug_report,     'color': const Color(0xFFFF6B6B), 'revealed': true},
      {'icon': Icons.help_outline,   'color': const Color(0xFFFF7043), 'revealed': false},
      {'icon': Icons.api,            'color': const Color(0xFFFF9800), 'revealed': true},
      {'icon': Icons.cloud,          'color': const Color(0xFFFFC107), 'revealed': true},
      {'icon': Icons.help_outline,   'color': const Color(0xFFAB47BC), 'revealed': false},
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      children: previewItems.map((item) {
        final isRevealed = item['revealed'] as bool;
        final color      = item['color'] as Color;
        final icon       = item['icon'] as IconData;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isRevealed ? color.withOpacity(0.15) : null,
            gradient: isRevealed
                ? null
                : LinearGradient(
                    colors: [color, color.withOpacity(0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            border: Border.all(
              color: isRevealed ? color.withOpacity(0.5) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: isRevealed ? 26 : 20,
                color: isRevealed ? color : Colors.white,
              ),
              if (isRevealed) ...[
                const SizedBox(height: 2),
                Text(
                  '?',
                  style: TextStyle(
                    fontSize: 8,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

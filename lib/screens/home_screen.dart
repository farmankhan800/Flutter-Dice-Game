import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0533),
              Color(0xFF2D0B4E),
              Color(0xFF0D001A),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    '🎲',
                    style: const TextStyle(fontSize: 80),
                  ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 16),

                  Text(
                    'DICE GAME',
                    style: GoogleFonts.poppins(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),

                  Text(
                    'Roll. Win. Dominate.',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.purple[200],
                      letterSpacing: 2,
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 60),

                  // Play Button
                  _HomeButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'PLAY NOW',
                    color: const Color(0xFF9B59B6),
                    onTap: () => Navigator.pushNamed(context, '/game'),
                  ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.3, end: 0),

                  const SizedBox(height: 16),

                  _HomeButton(
                    icon: Icons.leaderboard_rounded,
                    label: 'LEADERBOARD',
                    color: const Color(0xFF1ABC9C),
                    onTap: () => Navigator.pushNamed(context, '/leaderboard'),
                  ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.3, end: 0),

                  const SizedBox(height: 16),

                  _HomeButton(
                    icon: Icons.settings_rounded,
                    label: 'SETTINGS',
                    color: const Color(0xFF3498DB),
                    onTap: () => Navigator.pushNamed(context, '/settings'),
                  ).animate().fadeIn(delay: 700.ms).slideX(begin: -0.3, end: 0),

                  const SizedBox(height: 40),

                  Text(
                    'MAD Project — Flutter Dice Game',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white30,
                    ),
                  ).animate().fadeIn(delay: 900.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HomeButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}

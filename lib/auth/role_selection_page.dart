import 'package:flutter/material.dart';
import 'package:fofanavoyage/auth/client_otp_auth_page.dart';
import 'package:fofanavoyage/auth/connexion_page.dart';
import 'package:fofanavoyage/auth/widgets/connexion_widgets.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FBFF), Color(0xFFF1FAF4), Color(0xFFEAF7EF)],
            stops: [0.0, 0.58, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 10),
                const LoginHeader(),
                const Spacer(),
                const Text(
                  'Vous êtes ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF0B4F2A),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Choisissez votre espace pour continuer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF5F6B86),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 30),
                _RoleButton(
                  icon: Icons.person_rounded,
                  label: 'Client',
                  description: 'Connexion avec un code WhatsApp',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const ClientOtpAuthPage(isRegistration: false),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _RoleButton(
                  icon: Icons.badge_rounded,
                  label: 'Personnel',
                  description: 'Connexion avec vos identifiants actuels',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const LoginPage(showClientRegistration: false),
                      ),
                    );
                  },
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onPressed;

  const _RoleButton({
    required this.icon,
    required this.label,
    required this.description,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          foregroundColor: const Color(0xFF0B4F2A),
          side: BorderSide(
            color: const Color(0xFF0B4F2A).withValues(alpha: 0.2),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.88),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(description),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 17),
          ],
        ),
      ),
    );
  }
}

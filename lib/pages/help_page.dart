import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aide"),
        backgroundColor: AppColors.PrimApp,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            "Bienvenue sur la page d'aide 👋",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            "Si vous rencontrez un problème avec MeChat, voici quelques solutions rapides :",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),

          _helpTile(
            icon: Icons.chat_bubble_outline,
            title: "Comment démarrer une conversation ?",
            content:
            "Allez sur la page Discussions, cliquez sur le bouton ➕ pour commencer un nouveau chat.",
          ),
          _helpTile(
            icon: Icons.dark_mode_outlined,
            title: "Mode sombre",
            content:
            "Vous pouvez activer ou désactiver le mode sombre dans Paramètres > Apparence.",
          ),
          _helpTile(
            icon: Icons.notifications_none,
            title: "Notifications",
            content:
            "Assurez-vous que les notifications sont activées dans vos paramètres système et dans MeChat.",
          ),
          _helpTile(
            icon: Icons.lock_outline,
            title: "Sécurité & compte",
            content:
            "Pour changer de mot de passe ou sécuriser votre compte, allez dans Paramètres > Sécurité.",
          ),
          _helpTile(
            icon: Icons.support_agent,
            title: "Besoin d'aide supplémentaire ?",
            content:
            "Contactez notre support à : support@mechat.app",
          ),
        ],
      ),
    );
  }

  Widget _helpTile({required IconData icon, required String title, required String content}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: AppColors.PrimApp),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    content,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

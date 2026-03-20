import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Politique de confidentialité", style: TextStyle(color: AppColors.thirdApp)),
        backgroundColor: AppColors.PrimApp,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            "1. Introduction",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "Chez MeChat, nous respectons votre vie privée et nous nous engageons à protéger vos données personnelles. "
                "Cette politique explique quelles informations nous collectons et comment nous les utilisons.",
          ),
          SizedBox(height: 16),

          Text(
            "2. Données que nous collectons",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "- Identifiants et informations de compte (email, UID, nom d’utilisateur)\n"
                "- Contenu généré par l’utilisateur (messages, publications, commentaires, likes)\n"
                "- Données techniques (appareil, OS, logs d’erreurs)\n"
                "- Token de notification pour push",
          ),
          SizedBox(height: 16),

          Text(
            "3. Utilisation des données",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "- Pour envoyer/recevoir des messages et notifications\n"
                "- Pour afficher et gérer le fil d’actualité, les posts, commentaires et likes\n"
                "- Pour améliorer l’expérience utilisateur et la sécurité\n"
                "- Pour détecter et corriger les erreurs techniques",
          ),
          SizedBox(height: 16),

          Text(
            "4. Partage des données",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "- Nous ne vendons jamais vos données personnelles\n"
                "- Certaines données peuvent être traitées par des services tiers comme Firebase",
          ),
          SizedBox(height: 16),

          Text(
            "5. Sécurité",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "- Données stockées de manière sécurisée dans Firebase Firestore\n"
                "- Communication sécurisée via HTTPS\n"
                "- Accès limité aux personnes autorisées",
          ),
          SizedBox(height: 16),

          Text(
            "6. Vos droits",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            "- Supprimer votre compte et toutes vos données\n"
                "- Désactiver les notifications depuis l’application\n"
                "- Nous contacter pour toute question sur vos données",
          ),
          SizedBox(height: 16),

          Text(
            "7. Contact",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text("Pour toute question sur la vie privée ou vos données : support@mechatapp.com"),
        ],
      ),
    );
  }
}

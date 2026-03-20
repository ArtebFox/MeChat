import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/nottification_settings_page.dart';
import 'package:provider/provider.dart';
import 'package:mechat/theme/theme_provider.dart';
import 'package:mechat/pages/help_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres"),
        backgroundColor: AppColors.PrimApp,
      ),
      body: ListView(
        children: [

          // --- Section Apparence ---
          const ListTile(
            title: Text("Apparence", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SwitchListTile(
            title: const Text("Mode sombre"),
            secondary: const Icon(Icons.dark_mode),
            value: themeProvider.isDarkMode,
            onChanged: (val) => themeProvider.toggleTheme(val),
          ),
          ListTile(
            leading: const Icon(Icons.color_lens),
            title: const Text("Couleur principale"),
            onTap: () {
              // TODO: ouvrir un ColorPicker
            },
          ),

          const Divider(),

          // --- Section Notifications ---
          const ListTile(
            title: Text("Notifications", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SwitchListTile(
            title: const Text("Messages"),
            secondary: const Icon(Icons.message),
            value: true,
            onChanged: (val) {},
          ),
          SwitchListTile(
            title: const Text("Commentaires & Likes"),
            secondary: const Icon(Icons.notifications),
            value: true,
            onChanged: (val) {},
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text("Notifications(plus de parametres)"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationSettingsPage()),
              );
            },
          ),


          const Divider(),

          // --- Section Sécurité ---
          const ListTile(
            title: Text("Sécurité & Confidentialité", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Changer le mot de passe"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.block),
            title: const Text("Utilisateurs bloqués"),
            onTap: () {},
          ),

          const Divider(),

          // --- Section Aide ---
          const ListTile(
            title: Text("Support", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text("Centre d'aide"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HelpPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

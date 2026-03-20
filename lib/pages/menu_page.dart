import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/account.dart';
import 'package:mechat/pages/privacy_policy_page.dart';
import 'package:mechat/pages/settings_page.dart';
import 'package:mechat/services/notification/notification.dart';
import 'package:mechat/services/firebase/auth.dart';
import 'package:share_plus/share_plus.dart';

class MenuPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.PrimApp,
            ),
            child: Text("Menu", style: TextStyle(color: AppColors.thirdApp, fontSize: 20)),),
          ListTile(
            trailing: Icon(Icons.chevron_right),
            leading: Icon(Icons.account_box),
            title: Text("compte"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return AccountPage();
                  },
                ),
              );
            },
          ),


          ListTile(
            trailing: Icon(Icons.chevron_right),
            leading: Icon(Icons.settings),
            title: Text("parameter"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return SettingsPage();
                  },
                ),
              );
            },
          ),
          ListTile(
            trailing: Icon(Icons.chevron_right),
            leading: Icon(Icons.share),
            title: Text("Partage"),
            onTap: () {
              shareApp();
            },
          ),
          ListTile(
            trailing: Icon(Icons.chevron_right),
            leading: Icon(Icons.feedback),
            title: Text("Politique de confidentialité"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return PrivacyPolicyPage();
                  },
                ),
              );
            },
          ),
        ],
      ),
    );

  }
  void shareApp() {
    Share.share(
      "Hey ! Je teste une nouvelle app de chat appelée MeChat 😎."  " :https://console.firebase.google.com/u/0/project/mechat-d49ea/messaging "
          "Bientôt dispo sur Android et iOS !",
    );
  }
}

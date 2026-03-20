import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool messageNotif = true;
  bool likeNotif = true;
  bool commentNotif = true;
  bool followNotif = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AppColors.PrimApp,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Notifications de messages"),
            secondary: const Icon(Icons.message),
            value: messageNotif,
            onChanged: (val) {
              setState(() => messageNotif = val);
            },
          ),
          SwitchListTile(
            title: const Text("Notifications de likes"),
            secondary: const Icon(Icons.thumb_up),
            value: likeNotif,
            onChanged: (val) {
              setState(() => likeNotif = val);
            },
          ),
          SwitchListTile(
            title: const Text("Notifications de commentaires"),
            secondary: const Icon(Icons.comment),
            value: commentNotif,
            onChanged: (val) {
              setState(() => commentNotif = val);
            },
          ),
          SwitchListTile(
            title: const Text("Nouveaux abonnés"),
            secondary: const Icon(Icons.person_add),
            value: followNotif,
            onChanged: (val) {
              setState(() => followNotif = val);
            },
          ),
        ],
      ),
    );
  }
}

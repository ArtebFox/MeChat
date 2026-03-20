import 'package:firebase_auth/firebase_auth.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/account.dart';
import 'package:mechat/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:mechat/pages/actus.dart';
import 'package:mechat/pages/appel.dart';
import 'package:mechat/pages/menu_page.dart';
import 'package:mechat/pages/discussion.dart';
import 'package:mechat/services/firebase/auth.dart';
import 'package:mechat/pages/add_post_Page.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final User? user = AuthService().currentUser;
  List pages = [ActusPage(),DiscussionPage (), MenuPage()];
  int pageIndex = 0;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[pageIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.PrimApp, width: 0.3)),
        ),
        child: NavigationBar(
          selectedIndex: pageIndex,
          onDestinationSelected: (int index) {
            setState(() {
              pageIndex = index;
            });
          },
          backgroundColor: AppColors.PrimApp,
          indicatorColor: AppColors.SecApp,
          labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
                (states) {
              if (states.contains(MaterialState.selected)) {
                return const TextStyle(color: AppColors.SecApp, fontWeight: FontWeight.bold);
              }
              return const TextStyle(color: AppColors.thirdApp);
            },
          ),

          destinations: [
            NavigationDestination(icon: Icon(Icons.filter,color: AppColors.thirdApp,), label: "actus"),

            NavigationDestination(
              icon:
              Icon(Icons.message,color: AppColors.thirdApp,),
              label: "discussion",
            ),

            NavigationDestination(icon: Icon(Icons.menu,color: AppColors.thirdApp,), label: "menu"),

          ],
        ),
      ),

      appBar: AppBar(

        leading: const Image(image:AssetImage("assets/images/logo_mechat_drc.png") ) ,
        title
            : const Text("Mechat",style:
        TextStyle(color: AppColors.thirdApp)),
        centerTitle: true,
        titleTextStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
        ),
        backgroundColor: AppColors.PrimApp,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.SecApp,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPostPage()),
          );
        }
      ),
    );
  }

}

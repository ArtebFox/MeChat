

import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/home_page.dart';
import 'package:mechat/pages/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'dart:async';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});
  @override
  State<LoadingPage> createState() => LoadingPageState();
}

class LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();
    loadAnimation();
  }
  Future<Timer> loadAnimation() async{

    return Timer(
        const Duration(seconds: 5),
        onLoaded
    );
  }

  void onLoaded(){
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) =>   HomePage())
    );
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor:AppColors.PrimApp ,
      body: Center(
        child: Lottie.asset(
            "assets/lotties/mechat_drc_lottie.json", repeat: false
        ),
      ),
    );
  }
}
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/quiz_page.dart';
import 'package:mechat/widget/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:mechat/pages/signin_page.dart';
import 'package:mechat/pages/privacy_policy_page.dart';



class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  OnboardingPageState createState() => OnboardingPageState();
}

class OnboardingPageState extends State <OnboardingPage>{
  final PageController pageController = PageController();
  int currentpage = 0;

  @override
  Widget build ( BuildContext context){
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        actions: [
          TextButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(
                builder: (context) => const PrivacyPolicyPage()));
          }, child: Text("Privacy",
            style: TextStyle(
              fontWeight:FontWeight.bold,
              color: Colors.white,
            ),
          )
          ),
          TextButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(
                builder: (context) => const SigninPage()));
          }, child: Text("Sign in",
            style: TextStyle(
              fontWeight:FontWeight.bold,
              color: Colors.white,
            ),
          )
          )
        ],
        toolbarHeight: 80,
        backgroundColor: Colors.transparent,
        leading: const Image(image:AssetImage("assets/images/logo_mechat_drc.png") ) ,

      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView(
            controller:pageController,
            onPageChanged: (index){
              setState(() {
                currentpage = index;
              });
            },
            children: [
                  Onboarding(
                      tittle: 'MeChat pour la RDC',
                      subTittle: "Ton idée a un poids, laisses nous découvrir jusqu'à quel point.",
                      image: 'assets/images/rdc_img1.jpg'),
                  Onboarding(
                      tittle: 'MeChat',
                      subTittle: 'Des idées, des problemes, des solutions, dans la joie et la bonne humeur',
                      image: 'assets/images/rdc_img2.jpg'),
                  Onboarding(
                      tittle: 'Tout le monde est bienvenue !',
                      subTittle: "Bon voyage, bon parcours dans l'univers MeChat" ,
                      image: 'assets/images/stade.jpg')
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20) ,
            child: Column(
              mainAxisSize:MainAxisSize.min ,
              children: [

                Row(
                  mainAxisAlignment : MainAxisAlignment.center,
                  children: List.generate(
                      3,
                          (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.only(right: 5),
                        height: 10,
                        width: currentpage == index ? 20 : 10,
                        decoration: BoxDecoration(
                            color: currentpage ==  index? AppColors.SecApp: Colors.grey,
                            borderRadius: BorderRadius.circular(5)
                        ),
                      )),
                ),
                const SizedBox( height: 20,),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.PrimApp,
                          foregroundColor: Colors.black
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SigninPage()));
                      },
                      child: Text("get start",style: TextStyle(color: AppColors.thirdApp,fontSize: 15),)),)
              ],),)
        ],
      ) ,
    );
  }
}
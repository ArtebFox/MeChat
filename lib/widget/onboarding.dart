import 'package:flutter/material.dart';

class Onboarding extends StatelessWidget {

  final String tittle;
  final String subTittle;
  final String image;

  const Onboarding ({


    Key? key,
    required this.tittle,
    required this.subTittle,
    required this.image,
});

  @override
  Widget build(BuildContext context) {

    return Stack(

      children: [
        Positioned.fill(
            child: Image.asset(
              image,
              fit: BoxFit.cover,
            )),
        Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(tittle,
                    style:
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Text(
                    subTittle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20
                    ),
                  )
                ],
              ),
            ))
      ],
    );
  }
}
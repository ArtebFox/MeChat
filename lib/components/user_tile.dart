import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';

class UserTile extends StatelessWidget {
  final String text;
  final void Function()? onTap;
  const UserTile({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 20,vertical: 5),
          child: Row(
            children: [
              //icon
              Icon(Icons.person,color: AppColors.thirdApp,),
              const SizedBox(width: 20,),
              // user name
              Text(text,style: TextStyle(color: AppColors.thirdApp,fontSize: 18),)
            ],
          ),
        )

      );

  }
}
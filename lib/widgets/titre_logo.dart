import 'package:flutter/material.dart';
import 'package:esmtimes/utils/routeur.dart';

class TitreLogo extends StatelessWidget {
  const TitreLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamedAndRemoveUntil(
        context,
        Routeur.routeAccueil,
        (route) => false,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/logo2.jpeg', width: 36, height: 36,),
          const SizedBox(width: 8),
          const Text("ESM'Times"),
        ],
      ),
    );
  }
}
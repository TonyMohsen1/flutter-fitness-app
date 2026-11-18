// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

class SplashImage extends StatelessWidget {
  const SplashImage({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: SizedBox(
            child: Image.asset(
              "assets/images/logo.png",
              height: 300,
              width: 400,
            ),
          ),
        ),
      ],
    );
  }
}

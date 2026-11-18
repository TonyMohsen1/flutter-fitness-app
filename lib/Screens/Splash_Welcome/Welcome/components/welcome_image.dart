// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import '../../../../constants.dart';

class WelcomeImage extends StatelessWidget {
  const WelcomeImage({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'WELCOME TO FITTNESS APP',
          style: TextStyle(fontSize: 22, color: kPrimaryColor),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: defaultPadding * 1),
        Row(
          children: [
            Spacer(),
            SizedBox(
              child: Image.asset(
                "assets/images/logo.png",
                height: 300,
                width: 400,
              ),
            ),
            Spacer(),
          ],
        ),
      ],
    );
  }
}
//assets/icons/logo.svg
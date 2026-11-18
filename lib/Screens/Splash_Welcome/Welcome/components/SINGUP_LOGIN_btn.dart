import 'package:flutter/material.dart';

import '../../../../responsive.dart';
import '../../../Login/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

var listen = FirebaseAuth.instance;

class LoginAndSignupBtn extends StatelessWidget {
  const LoginAndSignupBtn({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width * 0.80;
    double buttonWidth = screenWidth * 0.475; // Set to 50% of the screen width
    double buttonheight = 95; // Set to 50% of the screen width
    double textfontSize = 20;
    return Column(
      children: [
        const SizedBox(height: 16),
        Responsive(
          desktop: SizedBox(
            width: 500,
            child: Hero(
              tag: "LOGIN_btn",
              child: SizedBox(
                width: 190.0, // Set the desired width
                height: 95,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return const LoginScreen();
                        },
                      ),
                    );
                  },
                  child: Text(
                    "LOGIN".toUpperCase(),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ),
          ),
          mobile: Hero(
            tag: "login_btn",
            child: SizedBox(
              width: buttonWidth,
              height: buttonheight, // Set the desired width
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return const LoginScreen();
                      },
                    ),
                  );
                },
                child: Text(
                  "LOGIN".toUpperCase(),
                  style: TextStyle(fontSize: textfontSize),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

Future<void> _signOut() async {
  await FirebaseAuth.instance.signOut();
}

// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import '../Screens/Splash_Welcome/Welcome/welcome_screen.dart';
import '../Screens/Signup/signup_screen.dart';
import '../Screens/client/home/Home_screen.dart';
import '../Screens/trainer/Home_trainer/Home_trainer_screen.dart';
import '../global_variables.dart';
import '../shared_preferences/shared_preferences.dart';

void NavigatohomeForUser(BuildContext context) {
  switch (Usertype) {
    case ("client"):
      NavigatoUSERhome(context);
      break;
    case ("trainer"):
      Navigatotrainerhome(context);
      break;
    default:
      NavigatoWelcome(context);
      break;
  }
}

void NavigatoUSERhome(BuildContext context) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) {
      return const HomePage();
    }),
  );
}

void Navigatotrainerhome(BuildContext context) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) {
      return const ClientsGrid();
    }),
  );
}

void NavigatoWelcome(BuildContext context) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) {
      return const WelcomeScreen();
    }),
  );
}

void popdialog(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop('dialog');
}

void NavigatoSignupScreen(BuildContext context) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) {
      return const SignUpScreen();
    }),
  );
}

void resetglobalVariable() {
  password = '';
  UserName = '';
  Name = '';
  moblienumber = '';
  photoURL = '';
  Usertype = '';
  login = false;
}

void logout(BuildContext context) {
  resetSharedVariable();
  resetglobalVariable();
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
    (route) => false,
  );
}

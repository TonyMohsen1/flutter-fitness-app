import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/NavigatoFunctions.dart';
import '../global_variables.dart' as globals;
import 'package:firebase_auth/firebase_auth.dart';

Future<void> getLoginStatus(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  globals.login = prefs.getBool('login') ?? false;
  globals.password = prefs.getString('password') ?? '';
  globals.UserName = prefs.getString('UserName') ?? '';
  globals.Name = prefs.getString('Name') ?? '';
  globals.moblienumber = prefs.getString('moblienumber') ?? '';
  globals.photoURL = prefs.getString('photoURL') ?? '';
  globals.Usertype = prefs.getString('Usertype') ?? '';
  User? user;
  if (globals.login) {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: globals.UserName,
        password: globals.password,
      );
      user = FirebaseAuth.instance.currentUser;
    } catch (e) {
      print("Error during auto-login: $e");
      user = null;
    }
    if (user == null) {
      if (globals.UserName.isNotEmpty && globals.password.isNotEmpty) {
        try {
          UserCredential userCredential =
              await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: globals.UserName,
            password: globals.password,
          );
          if (userCredential.user != null) {
            globals.login = true;
            // ignore: use_build_context_synchronously
            NavigatohomeForUser(context);
          }
        } catch (e) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool('login', false);
          await prefs.setString('password', "");
          await prefs.setString('UserName', "");
          await prefs.setString('Name', "");
          await prefs.setString('moblienumber', "");
          await prefs.setString('photoURL', "");
          await prefs.setString('Usertype', "");
          // ignore: use_build_context_synchronously
          showDialog(
            context: context,
            barrierDismissible: true,
            builder: (BuildContext context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                elevation: 0,
                backgroundColor: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error during auto-login: $e',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'You will be redirected to the login page in 5 seconds.',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 20)
                    ],
                  ),
                ),
              );
            },
          );
          await Future.delayed(const Duration(seconds: 5));
          // ignore: use_build_context_synchronously
          NavigatoWelcome(context);
        }
      }
    } else {
      // ignore: use_build_context_synchronously
      NavigatohomeForUser(context);
    }
  } else {
    // ignore: use_build_context_synchronously
    NavigatoWelcome(context);
  }
}

Future<void> setSharedVariable() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('login', globals.login);
  await prefs.setString('password', globals.password);
  await prefs.setString('UserName', globals.UserName);
  await prefs.setString('Name', globals.Name);
  await prefs.setString('moblienumber', globals.moblienumber);
  await prefs.setString('photoURL', globals.photoURL);
  await prefs.setString('Usertype', globals.Usertype);
}

Future<void> resetSharedVariable() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('login', false);
  await prefs.setString('password', "");
  await prefs.setString('UserName', "");
  await prefs.setString('Name', "");
  await prefs.setString('moblienumber', "");
  await prefs.setString('photoURL', "");
  await prefs.setString('Usertype', "");
}

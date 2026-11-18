// ignore_for_file: non_constant_identifier_names, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../../../global_variables.dart' as globals;
import '../../../../components/already_have_an_account_acheck.dart';
import '../../../../constants.dart';
import '../../../../shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../components/NavigatoFunctions.dart';
import '../../Signup/signup_screen.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({Key? key}) : super(key: key);

  @override
  LoginFormState createState() => LoginFormState();
}

class LoginFormState extends State<LoginForm> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final CollectionReference USERS =
      FirebaseFirestore.instance.collection('USERS');
  final CollectionReference admin_info =
      FirebaseFirestore.instance.collection('admin_info');
  var listen = FirebaseAuth.instance;
  User? user2;
  String State = "temp";
  String AlertDialogMass = "welcome";
  final credential = FirebaseAuth.instance;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    resetSharedVariable();
    listen = FirebaseAuth.instance;
    return Form(
      key: formKey,
      child: Column(
        children: [
          buildUsernameTextField(),
          buildPasswordTextField(),
          const SizedBox(height: defaultPadding),
          buildLoginButton(),
          const SizedBox(height: defaultPadding),
          buildAlreadyHaveAnAccountCheck(),
        ],
      ),
    );
  }

  Widget buildUsernameTextField() {
    return TextFormField(
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      cursorColor: kPrimaryColor,
      controller: usernameController,
      onChanged: (value) {
        globals.UserName = value.toLowerCase();
      },
      decoration: const InputDecoration(
        hintText: "Your email",
        prefixIcon: Padding(
          padding: EdgeInsets.all(defaultPadding),
          child: Icon(Icons.person),
        ),
      ),
    );
  }

  Widget buildPasswordTextField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: defaultPadding),
      child: TextFormField(
        textInputAction: TextInputAction.done,
        obscureText: true,
        cursorColor: kPrimaryColor,
        controller: passwordController,
        onChanged: (value) {
          globals.password = value;
        },
        validator: (value) {
          return _Valid(usernameController.text, passwordController.text);
        },
        decoration: const InputDecoration(
          hintText: "Your password",
          prefixIcon: Padding(
            padding: EdgeInsets.all(defaultPadding),
            child: Icon(Icons.lock),
          ),
        ),
      ),
    );
  }

  Widget buildLoginButton() {
    return Hero(
      tag: "login_btn",
      child: ElevatedButton(
        onPressed: () async {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return const Center(child: CircularProgressIndicator());
            },
          );
          await handleSignIn();
        },
        child: Text("Login".toUpperCase()),
      ),
    );
  }

  Widget buildAlreadyHaveAnAccountCheck() {
    return AlreadyHaveAnAccountCheck(
      press: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) {
            return const SignUpScreen();
          }),
        );
      },
    );
  }

  Future<void> handleSignIn() async {
    if (formKey.currentState!.validate()) {
      if (globals.login) {
        await handleSignOut();
      }
      try {
        await signInWithEmailAndPassword();
      } on FirebaseAuthException catch (e) {
        handleFirebaseAuthException(e);
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: kPrimaryColor,
        content: Text(AlertDialogMass),
      ));
    }
    popdialog(context);
  }

  Future<void> handleSignOut() async {
    await FirebaseAuth.instance.signOut();
    listen.authStateChanges().listen((user2) {});
    globals.login = false;
  }

  Future<void> signInWithEmailAndPassword() async {
    try {
      setState(() {
        AlertDialogMass = "welcome";
        globals.login = true;
      });
      await credential.signInWithEmailAndPassword(
        email: globals.UserName.toLowerCase(),
        password: globals.password,
      );
      listen.authStateChanges().listen((User? user) async {
        if (user != null) {
          await getUseronly(context);
          await setSharedVariable();
        }
      });
    } catch (e) {
      setState(() {
        AlertDialogMass = e.toString();
        globals.login = false;
      });
    }
  }

  void handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case "account-exists-with-different-credential":
      case "ERROR_WRONG_PASSWORD":
      case "wrong-password":
      case "ERROR_USER_NOT_FOUND":
      case "user-not-found":
      case "ERROR_INVALID_EMAIL":
      case "invalid-email":
        setState(() {
          AlertDialogMass = "Wrong email/password combination.";
          globals.login = false;
        });
        break;
      default:
        setState(() {
          AlertDialogMass = e.toString();
          globals.login = false;
        });
        break;
    }
  }

  String? _Valid(String email, String password) {
    if (email.isEmpty && password.isEmpty) {
      return 'Please enter your email and password';
    }
    if (email.isEmpty) {
      return 'Please enter your email';
    }
    if (password.isEmpty) {
      return 'Please enter your password';
    } else {
      return null;
    }
  }

  Future<void> getUseronly(BuildContext context) async {
    await USERS
        .doc(globals.UserName.toLowerCase())
        .get()
        .then((DocumentSnapshot doc) async {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        State = data["state"];
      }
    });
    if (State == "Active") {
      await USERS
          .doc(globals.UserName.toLowerCase())
          .collection("EssentialData")
          .doc("userInformation")
          .get()
          .then(
        (DocumentSnapshot doc) async {
          if (doc.exists) {
            final data = doc.data() as Map<String, dynamic>;
            globals.Name = data["Name"];
            globals.moblienumber = data["moblienumber"];
            globals.Usertype = data["Usertype"];
            globals.photoURL = data["photoURL"];
          } else {
            AlertDialogMass = "Email NOT Found";
            globals.login = false;
          }
          if (globals.login) {
            NavigatohomeForUser(context);
          }
        },
      );
    }
  }
}

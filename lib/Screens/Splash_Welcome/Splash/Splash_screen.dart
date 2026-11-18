import 'package:flutter/material.dart';
import 'dart:async';
import '../../../components/background.dart';
import '../../../constants.dart';
import '../../../responsive.dart';
import 'components/Splash_image.dart';
import '../../../shared_preferences/shared_preferences.dart';

class SplashScreenPage extends StatefulWidget {
  @override
  _SplashScreenPageState createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  @override
  void initState() {
    super.initState();
    startSplashScreen();
  }

  startSplashScreen() async {
    var duration = const Duration(seconds: 5);
    return Timer(duration, () {
      getLoginStatus(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBackgroundColor, // Set your desired background color
      body: Background(
        child: SingleChildScrollView(
          child: SafeArea(
            child: Responsive(
              desktop: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'WELCOME TO FITTNESS APP',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        SplashImage(),
                        SizedBox(
                          height: 20,
                        ),
                        Text(
                          'Your Personal fittness Coach',
                          style: TextStyle(
                            fontSize: 18,
                            color: kPrimaryLightColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              mobile: MobileSplashScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

class MobileSplashScreen extends StatelessWidget {
  const MobileSplashScreen({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          'WELCOME TO FITTNESS APP',
          style: TextStyle(fontSize: 28, color: kPrimaryColor),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: defaultPadding * 1.5),
        SplashImage(),
        SizedBox(
          height: 20,
        ),
        Text(
          'Your Personal fittness Coach',
          style: TextStyle(fontSize: 20, color: kBacktextColor),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

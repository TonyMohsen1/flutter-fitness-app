// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import '../../../../../constants.dart';
import '../../../../components/NavigatoFunctions.dart';
import '../../../../components/SquareButton.dart';
import '../../../ACTIVITIES/ActivitiesInfo.dart';
import '../../../BMR/screens/BMRhome.dart';
import '../../../CHATBOT/CHATBOT.dart';
import '../../../Score/Score.dart';
import '../../../TableCalendar/CalendarWithEvents.dart';
import '../../../select_trainer/select_trainer.dart';

class HomeForm extends StatefulWidget {
  const HomeForm({Key? key}) : super(key: key);

  @override
  HomeFormState createState() {
    return HomeFormState();
  }
}

class HomeFormState extends State<HomeForm> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SquareButton(
                      text: "ChatBot",
                      Imageurl: 'assets/images/ChatBot-removebg-preview.png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return ChatScreen();
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SquareButton(
                      text: "Activity",
                      Imageurl: 'assets/images/Activity-removebg-preview.png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return AllActivitiesPage();
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SquareButton(
                      text: "Calendar",
                      Imageurl: 'assets/images/Calendar-removebg-preview.png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return CalendarWithEvents();
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SquareButton(
                      text: "Score",
                      Imageurl: 'assets/images/Score-removebg-preview.png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return const WeeklyScorePage();
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SquareButton(
                      text: "BMR",
                      Imageurl:
                          'assets/images/unnamed-removebg-preview (2).png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return const BMRHomeScreen();
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SquareButton(
                      text: "trainer",
                      Imageurl: 'assets/images/Trainer+icon.png',
                      color: kPrimarybouttonColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return const TrainersGrid();
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                logout(context);
              },
              child: const Text(
                "Logout",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),
        ],
      ),
    );
  }
}

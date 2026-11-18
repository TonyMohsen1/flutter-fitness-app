import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../global_variables.dart' as globals;
import '../../constants.dart';
import 'package:intl/intl.dart';

// Define your Event class
class Event {
  final String name;
  final String time;
  final String withWhom;
  final bool isDone;
  final int timeDifference;

  Event(this.name, this.time, this.withWhom, this.isDone, this.timeDifference);

  factory Event.fromMap(Map<String, dynamic> data) {
    return Event(
      data['activityName'],
      data['time'],
      data['withWhom'],
      data['isDone'],
      data['timeDifference'],
    );
  }
}

class WeeklyScorePage extends StatefulWidget {
  const WeeklyScorePage({super.key});

  @override
  _WeeklyScorePageState createState() => _WeeklyScorePageState();
}

class _WeeklyScorePageState extends State<WeeklyScorePage> {
  DateTime currentWeekStart = _findCurrentWeekStart(DateTime.now());
  int doneActivities = 0;
  int correctActivities = 0;
  int incorrectActivities = 0;
  double percentage = 0.0;
  bool isLoading = true;
  String? errorMessage;
  List<Event> weeklyEvents = [];

  @override
  void initState() {
    super.initState();
    _fetchAndCalculateScores();
  }

  static DateTime _findCurrentWeekStart(DateTime date) {
    while (date.weekday != DateTime.saturday) {
      date = date.subtract(const Duration(days: 1));
    }
    return date;
  }

  DateTime get currentWeekEnd => currentWeekStart.add(const Duration(days: 6));

  Future<void> _fetchAndCalculateScores() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      var userDoc =
          FirebaseFirestore.instance.collection('USERS').doc(globals.UserName);
      var activitiesSnapshot = await userDoc.collection('Activities').get();

      int done = 0;
      int correct = 0;
      int incorrect = 0;
      List<Event> events = [];

      for (var document in activitiesSnapshot.docs) {
        var activitiesDateSnapshot = await userDoc
            .collection('Activities')
            .doc(document.id)
            .collection('${document.id} Activities')
            .get();

        for (var activity in activitiesDateSnapshot.docs) {
          var data = activity.data();
          var event = Event.fromMap(data);
          var timestamp = data['date'] as Timestamp;
          var activityDate = timestamp.toDate();

          if (activityDate.isAfter(currentWeekStart) &&
              activityDate
                  .isBefore(currentWeekEnd.add(const Duration(days: 1)))) {
            events.add(event);
            if (event.isDone) {
              done++;
              if (event.timeDifference >= -10 && event.timeDifference <= 10) {
                correct++;
              } else {
                incorrect++;
              }
            }
          }
        }
      }

      setState(() {
        doneActivities = done;
        correctActivities = correct;
        incorrectActivities = incorrect;
        percentage = done > 0 ? correct / done : 0;
        weeklyEvents = events;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load data: $e';
      });
    }
  }

  void _goToPreviousWeek() {
    setState(() {
      currentWeekStart = currentWeekStart.subtract(const Duration(days: 7));
      _fetchAndCalculateScores();
    });
  }

  void _goToNextWeek() {
    setState(() {
      currentWeekStart = currentWeekStart.add(const Duration(days: 7));
      _fetchAndCalculateScores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Weekly Score', style: TextStyle(color: Colors.white)),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: kBackTextColor),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : errorMessage != null
              ? Center(
                  child: Text(errorMessage!,
                      style: const TextStyle(color: kBackTextColor)))
              : Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: kPrimaryColor),
                            onPressed: _goToPreviousWeek,
                          ),
                          Text(
                            'Week of ${DateFormat('MMM dd, yyyy').format(currentWeekStart)}',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: kPrimaryColor),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward,
                                color: kPrimaryColor),
                            onPressed: _goToNextWeek,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.check_circle,
                                      color: kPrimaryColor),
                                  const SizedBox(width: 8),
                                  const Text('Done activities:',
                                      style: TextStyle(
                                          fontSize: 18, color: kBackTextColor)),
                                  const Spacer(),
                                  Text(doneActivities.toString(),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.done_all,
                                      color: Colors.green),
                                  const SizedBox(width: 8),
                                  const Text('Correct activities:',
                                      style: TextStyle(
                                          fontSize: 18, color: kBackTextColor)),
                                  const Spacer(),
                                  Text(correctActivities.toString(),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.error, color: Colors.red),
                                  const SizedBox(width: 8),
                                  const Text('Incorrect activities:',
                                      style: TextStyle(
                                          fontSize: 18, color: kBackTextColor)),
                                  const Spacer(),
                                  Text(incorrectActivities.toString(),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Center(
                                child: CircularPercentIndicator(
                                  radius: 100.0,
                                  lineWidth: 10.0,
                                  percent: percentage,
                                  center: Text(
                                    "${(percentage * 100).toStringAsFixed(1)}%",
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: kBackTextColor),
                                  ),
                                  progressColor: kPrimaryColor,
                                  backgroundColor: kPrimaryLightColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Weekly Activities',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor)),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: weeklyEvents.length,
                          itemBuilder: (context, index) {
                            final event = weeklyEvents[index];
                            return Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                title: Text(event.name,
                                    style: const TextStyle(
                                        color: kPrimaryColor,
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  'Time: ${event.time}\nWith: ${event.withWhom}\nStatus: ${event.isDone ? 'Done' : 'Pending'}',
                                  style: const TextStyle(color: kBackTextColor),
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

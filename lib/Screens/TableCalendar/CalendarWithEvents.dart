// ignore_for_file: file_names, use_key_in_widget_constructors, library_private_types_in_public_api

import 'dart:collection';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../global_variables.dart' as globals;
import '../../constants.dart';
import 'package:intl/intl.dart' as intl;

// Define your Event class
class Event {
  final String name;
  final String time;
  final String withWhom;
  bool isDone;
  final String documentId;
  final DateTime date;

  Event(this.name, this.time, this.withWhom, this.isDone, this.documentId,
      this.date);

  factory Event.fromMap(Map<String, dynamic> data, String documentId) {
    return Event(
      data['activityName'],
      data['time'],
      data['withWhom'],
      data['isDone'],
      documentId,
      (data['date'] as Timestamp)
          .toDate(), // Convert Firestore Timestamp to DateTime
    );
  }
}

class CalendarWithEvents extends StatefulWidget {
  @override
  _CalendarWithEventsState createState() => _CalendarWithEventsState();
}

class _CalendarWithEventsState extends State<CalendarWithEvents> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;
  LinkedHashMap<DateTime, List<Event>> events =
      LinkedHashMap<DateTime, List<Event>>();
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAndSetEvents(); // Call the function to fetch events
  }

  // Function to fetch events from Firestore and update the state
  Future<void> _fetchAndSetEvents() async {
    try {
      Map<DateTime, List<Event>> fetchedEvents =
          await _fetchEventsFromFirestore();
      setState(() {
        events = LinkedHashMap<DateTime, List<Event>>(
          equals: isSameDay,
          hashCode: getHashCode,
        )..addAll(fetchedEvents);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load events: $e';
      });
    }
  }

  int getHashCode(DateTime key) =>
      key.day * 1000000 + key.month * 10000 + key.year;

  List<Event> _getEventsForDay(DateTime day) {
    return events[day] ?? [];
  }

  Future<Map<DateTime, List<Event>>> _fetchEventsFromFirestore() async {
    var userDoc =
        FirebaseFirestore.instance.collection('USERS').doc(globals.UserName);
    var activitiesSnapshot = await userDoc.collection('Activities').get();

    Map<DateTime, List<Event>> newEvents = {};
    for (var document in activitiesSnapshot.docs) {
      var activitiesDateSnapshot = await userDoc
          .collection('Activities')
          .doc(document.id)
          .collection('${document.id} Activities')
          .get();

      for (var activity in activitiesDateSnapshot.docs) {
        var data = activity.data();
        var event = Event.fromMap(data, activity.id); // Pass documentId here
        var timestamp = data['date'] as Timestamp;
        var date = DateTime(timestamp.toDate().year, timestamp.toDate().month,
            timestamp.toDate().day);
        newEvents.update(date, (value) => value..add(event),
            ifAbsent: () => [event]);
      }
    }
    return newEvents;
  }

  DateTime combineDateTimeWithTime(DateTime date, String timeStr) {
    // Parse the time string
    int hour = int.parse(timeStr.split(':')[0].trim());
    int minute = int.parse(timeStr.split(':')[1].split(' ')[0].trim());

    if (timeStr.endsWith('PM') && hour != 12) {
      hour += 12;
    } else if (timeStr.endsWith('AM') && hour == 12) {
      hour = 0;
    }
    print(DateTime(date.year, date.month, date.day, hour, minute));
    // Create a new DateTime object combining date and time
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  void _toggleActivityDone(Event event) {
    DateTime activityTime = combineDateTimeWithTime(event.date, event.time);
    bool currentDoneState = event.isDone;
    DocumentReference activityDoc = FirebaseFirestore.instance
        .collection('USERS')
        .doc(globals.UserName)
        .collection('Activities')
        .doc(intl.DateFormat('yyyy-MM-dd').format(event.date))
        .collection(
            '${intl.DateFormat('yyyy-MM-dd').format(event.date)} Activities')
        .doc(event.documentId);
    print(intl.DateFormat('yyyy-MM-dd').format(event.date));
    print(event.documentId);
    activityDoc.update({
      'isDone': !currentDoneState,
      'timeDifference': DateTime.now().difference(activityTime).inMinutes,
    }).then((_) {
      print('Activity completion status toggled!');
      setState(() {
        event.isDone = !event.isDone;
      });
    }).catchError((error) {
      print('Error updating activity: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: kPrimaryColor,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : Column(
                  children: <Widget>[
                    TableCalendar<Event>(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(selectedDay, day),
                      onDaySelected: (selectDay, focusDay) {
                        setState(() {
                          selectedDay = selectDay;
                          focusedDay = focusDay;
                        });
                      },
                      eventLoader: _getEventsForDay,
                      headerStyle: const HeaderStyle(
                        titleTextStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: kPrimaryColor,
                        ),
                      ),
                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: kPrimaryLightColor,
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: kPrimaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                        weekendStyle: TextStyle(
                          color: kPrimaryLightColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },
                    ),
                    Expanded(
                      child: selectedDay == null ||
                              _getEventsForDay(selectedDay!).isEmpty
                          ? const Center(
                              child: Text(
                                'No activities for the selected day',
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _getEventsForDay(selectedDay!).length,
                              itemBuilder: (context, index) {
                                var event =
                                    _getEventsForDay(selectedDay!)[index];
                                return Card(
                                  elevation: 3,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 16),
                                  child: ListTile(
                                    title: Text(
                                      event.name,
                                      style: const TextStyle(
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold,
                                          color: kPrimaryColor),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          "Time: ${event.time}",
                                          style: const TextStyle(
                                              fontSize: 14.0,
                                              color: kPrimaryLightColor),
                                        ),
                                        Text(
                                          "With: ${event.withWhom}",
                                          style: const TextStyle(
                                              fontSize: 14.0,
                                              color: kPrimaryLightColor),
                                        ),
                                        const SizedBox(height: 4),
                                        ElevatedButton(
                                          onPressed: () {
                                            _toggleActivityDone(
                                                event); // Pass the event object directly
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: event.isDone
                                                ? Colors.green
                                                : Colors.red,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(event.isDone
                                              ? 'Done'
                                              : 'Pending'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

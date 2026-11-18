import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../constants.dart';

class ActivitiesTablePage extends StatefulWidget {
  final String date;
  final String username; // Add username as a parameter
  const ActivitiesTablePage(
      {super.key, required this.date, required this.username});

  @override
  _ActivitiesTablePageState createState() => _ActivitiesTablePageState();
}

class _ActivitiesTablePageState extends State<ActivitiesTablePage> {
  late CollectionReference<Map<String, dynamic>> _ActivitiesCollection;
  late DateTime _selectedDate;
  bool isDone = false; // Added for tracking completion status

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.parse(widget.date);
    _updateActivitiesCollection();
  }

  DateTime combineDateTimeWithTime(DateTime date, String timeStr) {
    int hour = int.parse(timeStr.split(':')[0].trim());
    int minute = int.parse(timeStr.split(':')[1].split(' ')[0].trim());

    if (timeStr.endsWith('PM') && hour != 12) {
      hour += 12;
    } else if (timeStr.endsWith('AM') && hour == 12) {
      hour = 0;
    }
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  void _addActivityToFirestore(
      String activityName, String time, String withWhom, bool isDone) {
    if (activityName.isNotEmpty && time.isNotEmpty && withWhom.isNotEmpty) {
      final formattedDate = intl.DateFormat('yyyy-MM-dd').format(_selectedDate);
      combineDateTimeWithTime(_selectedDate, time);
      FirebaseFirestore.instance
          .collection('USERS')
          .doc(widget.username) // Use the passed username
          .collection('Activities')
          .doc(formattedDate)
          .collection('$formattedDate Activities')
          .add({
        'activityName': activityName,
        'time': time,
        'withWhom': withWhom,
        'isDone': isDone,
        'date': _selectedDate,
        'timeDifference': 0,
      });
      final DocumentReference<Map<String, dynamic>> documentReference =
          FirebaseFirestore.instance
              .collection('USERS')
              .doc(widget.username) // Use the passed username
              .collection('Activities')
              .doc(formattedDate);
      documentReference
          .get()
          .then((DocumentSnapshot<Map<String, dynamic>> documentSnapshot) {
        if (documentSnapshot.exists) {
          print('Document already exists. No need to update "CreatedOn".');
        } else {
          documentReference.set({
            'CreatedOn': DateTime.now(),
          }).then((value) {
            print('Document created successfully.');
          }).catchError((error) {
            print('Error creating document: $error');
          });
        }
      }).catchError((error) {
        print('Error checking if document exists: $error');
      });
    }
  }

  String _getDayName(DateTime date) {
    final daysOfWeekEnglish = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    return daysOfWeekEnglish[date.weekday];
  }

  void _toggleActivityDone(Map<String, dynamic> activity, String documentId) {
    DateTime Time = combineDateTimeWithTime(_selectedDate, activity['time']);
    bool currentDoneState = activity['isDone'];
    FirebaseFirestore.instance
        .collection('USERS')
        .doc(widget.username) // Use the passed username
        .collection('Activities')
        .doc(intl.DateFormat('yyyy-MM-dd').format(_selectedDate))
        .collection(
            '${intl.DateFormat('yyyy-MM-dd').format(_selectedDate)} Activities')
        .doc(documentId)
        .update({
      'isDone': !currentDoneState,
      'timeDifference': DateTime.now().difference(Time).inMinutes,
    }).then((_) {
      print('Activity completion status toggled!');
    }).catchError((error) {
      print('Error updating activity: $error');
    });
  }

  void _removeDocument(String documentId) {
    final String formattedDate =
        intl.DateFormat('yyyy-MM-dd').format(_selectedDate);
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final DocumentReference dateDocRef = firestore
        .collection('USERS')
        .doc(widget.username) // Use the passed username
        .collection('Activities')
        .doc(formattedDate);
    final DocumentReference activityDocRef =
        dateDocRef.collection('$formattedDate Activities').doc(documentId);
    activityDocRef.delete().then((_) {
      print('Document successfully deleted!');
      dateDocRef.collection('$formattedDate Activities').get().then((snapshot) {
        if (snapshot.docs.isEmpty) {
          dateDocRef.delete().then((_) {
            print(
                'Date document successfully deleted as it was the last activity!');
          }).catchError((error) {
            print('Error removing date document: $error');
          });
        }
      }).catchError((error) {
        print('Error checking remaining documents: $error');
      });
    }).catchError((error) {
      print('Error removing activity document: $error');
    });
  }

  void _updateActivitiesCollection() {
    final String formattedDate =
        intl.DateFormat('yyyy-MM-dd').format(_selectedDate);
    _ActivitiesCollection = FirebaseFirestore.instance
        .collection('USERS')
        .doc(widget.username) // Use the passed username
        .collection('Activities')
        .doc(formattedDate)
        .collection('$formattedDate Activities');
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: kBackgroundColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 2 * defaultPadding),
              _buildTableTitle(),
              _buildDateSelector(),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildTableHeadersAndRows(),
                ),
              ),
              if (_selectedDate.isAfter(today) ||
                  _selectedDate.isAtSameMomentAs(today))
                Align(
                  alignment: Alignment.bottomCenter,
                  child: FloatingActionButton(
                    onPressed: _showAddActivitiesDialog,
                    tooltip: 'Add Activity',
                    backgroundColor: kPrimaryButtonColor,
                    child: const Icon(Icons.add),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableTitle() {
    return const Center(
      child: Text(
        'Day\'s Activity Schedule',
        style: TextStyle(
            fontSize: 30.0, fontWeight: FontWeight.bold, color: kBackTextColor),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          child: Column(
            children: [
              const Text(
                'Select Day',
                style: TextStyle(fontSize: 22, color: kPrimaryLightColor),
              ),
              Text(
                '${_getDayName(_selectedDate)} - ${intl.DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                style: const TextStyle(fontSize: 20, color: kPrimaryLightColor),
              ),
            ],
          ),
          onPressed: () {
            showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                builder: (BuildContext context, Widget? child) {
                  return Theme(
                    data: ThemeData.light().copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: kPrimaryColor, // header background color
                        onPrimary: Colors.white, // header text color
                        onSurface: Colors.black, // body text color
                      ),
                      dialogBackgroundColor:
                          kBackgroundColor, // background color of the dialog
                    ),
                    child: child!,
                  );
                }).then((selectedDate) {
              if (selectedDate != null) {
                setState(() {
                  _selectedDate = selectedDate;
                  _updateActivitiesCollection();
                });
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildTableHeadersAndRows() {
    return Column(
      children: [
        _buildTableHeaders(),
        _buildTableRows(),
      ],
    );
  }

  Widget _buildTableHeaders() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50.0),
      child: Container(
        decoration: const BoxDecoration(
          color: kPrimaryButtonColor,
        ),
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                _buildHeaderCell('Activity\nTime'),
                _buildHeaderCell('Participants'),
                _buildHeaderCell('Done'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String title) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(defaultPadding),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildTableRows() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _ActivitiesCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        List<TableRow> rows = [];
        rows.add(_buildSpacerRow());

        for (var doc in snapshot.data!.docs) {
          Map<String, dynamic> activity = doc.data();
          String documentId = doc.id;
          rows.add(TableRow(
            children: [
              _buildActivityCell(activity['activityName'], activity['time']),
              _buildActivityCell(activity['withWhom']),
              _buildActionableCell(activity, documentId),
            ],
          ));
          rows.add(_buildSpacerRow());
        }

        return Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: rows,
        );
      },
    );
  }

  Widget _buildActivityCell(String primaryText, [String? secondaryText]) {
    return SingleChildScrollView(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(defaultPadding),
        height: 60,
        decoration: BoxDecoration(
          color: kPrimaryLightColor,
          borderRadius: BorderRadius.circular(50.0),
        ),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: const TextStyle(fontSize: 14.0, color: kBackTextColor),
            children: [
              TextSpan(text: primaryText),
              if (secondaryText != null)
                TextSpan(
                  text: '\n$secondaryText',
                  style: const TextStyle(fontSize: 12.0, color: kPrimaryColor),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionableCell(Map<String, dynamic> activity, String documentId,
      {bool isHeader = false}) {
    return ClipRRect(
      borderRadius: isHeader ? BorderRadius.zero : BorderRadius.circular(50.0),
      child: SingleChildScrollView(
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: isHeader ? null : kPrimaryLightColor,
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () {
                    _toggleActivityDone(activity, documentId);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: kBackTextColor,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.center,
                  ),
                  child: Text(
                    activity['isDone'] ? 'Yes' : 'No',
                    style: const TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
              if (!isHeader)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    iconSize: 22.0,
                    icon: const Icon(Icons.close, color: kPrimaryColor),
                    onPressed: () {
                      _removeDocument(documentId);
                    },
                    padding: const EdgeInsets.all(4.0),
                    constraints: const BoxConstraints(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  TableRow _buildSpacerRow() {
    return const TableRow(
      children: [
        TableCell(
          child: SizedBox(height: 10.0),
        ),
        TableCell(
          child: SizedBox(height: 10.0),
        ),
        TableCell(
          child: SizedBox(height: 10.0),
        ),
      ],
    );
  }

  void _showAddActivitiesDialog() {
    TextEditingController activityNameController = TextEditingController();
    TextEditingController timeController = TextEditingController();
    TextEditingController withWhomController = TextEditingController();
    GlobalKey<FormState> _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add New Activity'),
          titleTextStyle: const TextStyle(color: kPrimaryColor),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: ListBody(
                children: <Widget>[
                  TextFormField(
                    controller: activityNameController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Activity Name',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an activity name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: defaultPadding),
                  TextFormField(
                    controller: timeController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Time (e.g., 3:00 PM)',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a time';
                      }
                      return null;
                    },
                    onTap: () async {
                      FocusScope.of(context).requestFocus(FocusNode());
                      TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                        builder: (BuildContext context, Widget? child) {
                          return Theme(
                            data: ThemeData.light().copyWith(
                              colorScheme: const ColorScheme.light(
                                primary:
                                    kPrimaryColor, // header background color
                                onPrimary: Colors.white, // header text color
                                onSurface:
                                    Colors.black, // body text and dial color
                              ),
                              dialogBackgroundColor:
                                  kBackgroundColor, // background color of the dialog
                              buttonTheme: const ButtonThemeData(
                                colorScheme: ColorScheme.light(
                                  primary:
                                      kPrimaryButtonColor, // OK/Cancel button color
                                ),
                              ),
                              timePickerTheme: const TimePickerThemeData(
                                dialHandColor:
                                    kPrimaryColor, // color of the clock hand
                                dialTextColor:
                                    kPrimaryLightColor, // color of the clock text
                                dayPeriodTextColor:
                                    kPrimaryColor, // AM/PM text color (if applicable)
                                helpTextStyle: TextStyle(
                                  color:
                                      kPrimaryLightColor, // helper text color
                                ),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (pickedTime != null) {
                        DateTime parsedTime = DateTime(
                          _selectedDate.year,
                          _selectedDate.month,
                          _selectedDate.day,
                          pickedTime.hour,
                          pickedTime.minute,
                        );
                        String formattedTime =
                            intl.DateFormat('h:mm a').format(parsedTime);
                        timeController.text = formattedTime;
                      }
                    },
                  ),
                  const SizedBox(height: defaultPadding),
                  TextFormField(
                    controller: withWhomController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Participants',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter participant names';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child:
                  const Text('Cancel', style: TextStyle(color: kPrimaryColor)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Add', style: TextStyle(color: kPrimaryColor)),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _addActivityToFirestore(
                    activityNameController.text,
                    timeController.text,
                    withWhomController.text,
                    isDone,
                  );
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }
}

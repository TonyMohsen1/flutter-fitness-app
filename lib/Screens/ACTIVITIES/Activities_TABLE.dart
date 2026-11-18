import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../global_variables.dart' as globals;
import '../../constants.dart';
import 'Notification_handel.dart';

class ActivitiesTablePage extends StatefulWidget {
  final String date;
  const ActivitiesTablePage({Key? key, required this.date}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _ActivitiesTablePageState createState() => _ActivitiesTablePageState();
}

class _ActivitiesTablePageState extends State<ActivitiesTablePage> {
  // ignore: non_constant_identifier_names
  late CollectionReference<Map<String, dynamic>> _ActivitiesCollection;
  late DateTime _selectedDate;
  bool isDone = false; // Added for tracking completion status

  @override
  void initState() {
    super.initState();
    ini_Notification();
    _selectedDate = DateTime.parse(widget.date);
    _updateActivitiesCollection();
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

  void _addActivityToFirestore(
      String activityName, String time, String withWhom, bool isDone) {
    if (activityName.isNotEmpty && time.isNotEmpty && withWhom.isNotEmpty) {
      final formattedDate = intl.DateFormat('yyyy-MM-dd').format(_selectedDate);
      DateTime Time = combineDateTimeWithTime(_selectedDate, time);
      FirebaseFirestore.instance
          .collection('USERS')
          .doc(globals.UserName)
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
      }).then((DocumentReference<Map<String, dynamic>> documentReference) {
        scheduleActivityNotification(
            documentReference.id.hashCode, activityName, Time);
      });
      final DocumentReference<Map<String, dynamic>> documentReference =
          FirebaseFirestore.instance
              .collection('USERS')
              .doc(globals.UserName)
              .collection('Activities')
              .doc(formattedDate);
      documentReference
          .get()
          .then((DocumentSnapshot<Map<String, dynamic>> documentSnapshot) {
        if (documentSnapshot.exists) {
          // Document already exists, do not update "CreatedOn"
          print('Document already exists. No need to update "CreatedOn".');
        } else {
          // Document does not exist, set "CreatedOn" to DateTime.now()
          documentReference.set({
            'CreatedOn': DateTime.now(),
            // Add other fields if needed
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
        .doc(globals.UserName)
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
        .doc(globals.UserName)
        .collection('Activities')
        .doc(formattedDate);
    // Reference to the specific activity to be deleted.
    final DocumentReference activityDocRef =
        dateDocRef.collection('$formattedDate Activities').doc(documentId);
    //try to cancelNotification:
    cancelNotification(documentId.hashCode);
    // Delete the specific activity document.
    activityDocRef.delete().then((_) {
      print('Document successfully deleted!');
      // Check if there are any activities left for that date.
      dateDocRef.collection('$formattedDate Activities').get().then((snapshot) {
        if (snapshot.docs.isEmpty) {
          // If no activities are left, delete the date document.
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
        .doc(globals.UserName)
        .collection('Activities')
        .doc(formattedDate)
        .collection('$formattedDate Activities');
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    // Create a new DateTime object representing today (midnight) by stripping the time components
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

        // Initialize an empty list of TableRow elements
        List<TableRow> rows = [];

        // Optionally add a spacer row at the top
        rows.add(_buildSpacerRow());

        // Iterate over each document snapshot
        for (var doc in snapshot.data!.docs) {
          Map<String, dynamic> activity = doc.data();
          String documentId = doc.id;
          // Build a TableRow for each document and add to the list
          rows.add(TableRow(
            children: [
              _buildActivityCell(activity['activityName'], activity['time']),
              _buildActivityCell(activity['withWhom']),
              _buildActionableCell(activity, documentId),
            ],
          ));

          // Optionally add a spacer row after each data row
          rows.add(_buildSpacerRow());
        }

        // Return a Table with all TableRow elements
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
              // Centered text for activity completion status
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () {
                    _toggleActivityDone(activity, documentId);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: kBackTextColor,
                    padding: EdgeInsets.zero, // Reduces default padding
                    alignment: Alignment.center,
                  ),
                  child: Text(
                    activity['isDone'] ? 'Yes' : 'No',
                    style: const TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
              // Conditional placement of the delete button in the top right corner
              if (!isHeader)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    iconSize: 22.0,
                    icon: const Icon(Icons.close, color: kPrimaryColor),
                    onPressed: () {
                      _removeDocument(documentId);
                    },
                    padding: const EdgeInsets.all(
                        4.0), // Reduced padding to fit the button better in the corner
                    constraints:
                        const BoxConstraints(), // Removes constraints to allow smaller padding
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
    GlobalKey<FormState> _formKey =
        GlobalKey<FormState>(); // For form validation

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
                      FocusScope.of(context).requestFocus(
                          FocusNode()); // Prevent keyboard from appearing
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
                  //const SizedBox(height: defaultPadding),
                  //SwitchListTile(
                  //  title: const Text('Done'),
                  //  value: isDone,
                  //  onChanged: (bool value) {
                  //    setState(() {
                  //      isDone = value;
                  //    });
                  //  },
                  //  activeColor: kPrimaryColor,
                  // ),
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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../../../components/background.dart';
import '../../../constants.dart';
import 'Activities_TABLE.dart';

class AllActivitiesPage extends StatelessWidget {
  final String username;

  const AllActivitiesPage({Key? key, required this.username}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30.0),
            Container(
              padding: const EdgeInsets.all(16.0),
              child: const Center(
                child: Text(
                  'Activities',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: getAllActivitiesFromFirebase(),
                builder: (context,
                    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>>
                        snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData ||
                      snapshot.data == null ||
                      snapshot.data!.docs.isEmpty) {
                    final String currentDate =
                        intl.DateFormat('yyyy-MM-dd').format(DateTime.now());
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ActivitiesTablePage(
                                    date: currentDate,
                                    username:
                                        username, // Pass the username here
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'No Activities available.',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final activities = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      final date = activities[index].id;
                      return Card(
                        elevation: 4.0,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: ListTile(
                          title: Text(
                            'Activities on $date',
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                          ),
                          onTap: () {
                            // Navigate to the detailed report page using the report data
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ActivitiesTablePage(
                                  date: date,
                                  username: username, // Pass the username here
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllActivitiesFromFirebase() {
    return FirebaseFirestore.instance
        .collection('USERS')
        .doc(username) // Use the passed username
        .collection('Activities')
        .snapshots();
  }
}

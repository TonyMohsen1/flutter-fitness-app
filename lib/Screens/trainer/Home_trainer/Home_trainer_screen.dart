import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../components/NavigatoFunctions.dart';
import '../../../global_variables.dart' as globals;
import '../ACTIVITIES/ActivitiesInfo.dart';

class ClientsGrid extends StatelessWidget {
  const ClientsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF52C4B8), Color(0xFF007D7E)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24.0, 48.0, 24.0, 24.0),
              child: Text(
                'Select a Client',
                style: TextStyle(
                  fontSize: 32.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const Expanded(
              child: ClientsGridBody(),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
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
            ),
          ],
        ),
      ),
    );
  }
}

class ClientsGridBody extends StatelessWidget {
  const ClientsGridBody({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference<Map<String, dynamic>> patientsCollection =
        FirebaseFirestore.instance.collection('USERS');

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: patientsCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No clients found.'));
        }

        final patients = snapshot.data!.docs;

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.75, // Adjust the aspect ratio
          ),
          itemCount: patients.length,
          itemBuilder: (context, index) {
            final patientUsername = patients[index].id;
            final patientData = patients[index].data() as Map<String, dynamic>?;

            if (patientData == null) {
              return _buildErrorWidget('Invalid data structure', index);
            }

            final essentialDataRef = patientsCollection
                .doc(patientUsername)
                .collection("EssentialData")
                .doc("userInformation");

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: essentialDataRef.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return _buildErrorWidget('No data found', index);
                }

                final essentialData = snapshot.data!.data();

                if (essentialData == null) {
                  return _buildErrorWidget(
                      'Invalid essential data structure', index);
                }

                final userType = essentialData['Usertype'];
                if (userType != 'client') {
                  return const SizedBox.shrink(); // Skip non-client users
                }

                // Check the trainer information
                final trainerInfoRef = patientsCollection
                    .doc(patientUsername)
                    .collection("trainer information")
                    .doc("trainer information");

                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: trainerInfoRef.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const SizedBox
                          .shrink(); // Skip if no trainer information
                    }

                    final trainerInfo = snapshot.data!.data();
                    if (trainerInfo == null ||
                        trainerInfo['trainer username'] != globals.UserName) {
                      return const SizedBox
                          .shrink(); // Skip if not the correct trainer
                    }

                    final photoURL = essentialData['photoURL'];
                    final patientName = essentialData['Name'];
                    final phoneNumber = essentialData['moblienumber'];

                    return _buildPatientCard(context, patientUsername, photoURL,
                        patientName, phoneNumber);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildErrorWidget(String message, int index) {
    return Center(child: Text('$message for client at index $index'));
  }

  Widget _buildPatientCard(BuildContext context, String patientUsername,
      String photoURL, String patientName, String phoneNumber) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) {
            return AllActivitiesPage(username: patientUsername);
          }),
        );
      },
      child: Card(
        elevation: 12.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircularPhoto(photoURL),
              const SizedBox(height: 16.0),
              Text(
                patientName,
                style: const TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                phoneNumber,
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircularPhoto(String photoURL) {
    return Container(
      width: 120.0,
      height: 120.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8.0,
            offset: const Offset(0, 4),
          ),
        ],
        image: DecorationImage(
          fit: BoxFit.cover,
          image: CachedNetworkImageProvider(photoURL),
        ),
      ),
    );
  }
}

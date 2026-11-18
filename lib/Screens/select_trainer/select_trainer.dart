import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../global_variables.dart' as globals;

class TrainersGrid extends StatelessWidget {
  const TrainersGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomRight,
            colors: [Color(0xFF52C4B8), Color(0xFF007D7E)],
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.0, 48.0, 24.0, 24.0),
              child: Text(
                'Select a Trainer',
                style: TextStyle(
                  fontSize: 32.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: TrainersGridBody(),
            ),
          ],
        ),
      ),
    );
  }
}

class TrainersGridBody extends StatelessWidget {
  const TrainersGridBody({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference<Map<String, dynamic>> usersCollection =
        FirebaseFirestore.instance.collection('USERS');

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: usersCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No trainers found.'));
        }

        final trainersDocs = snapshot.data!.docs;

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.75, // Adjust the aspect ratio
          ),
          itemCount: trainersDocs.length,
          itemBuilder: (context, index) {
            final trainerUsername = trainersDocs[index].id;

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: usersCollection
                  .doc(trainerUsername)
                  .collection('EssentialData')
                  .doc('userInformation')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return _buildErrorWidget('No data found', index);
                }

                final trainerData = snapshot.data!.data();

                if (trainerData == null) {
                  return _buildErrorWidget('Invalid data structure', index);
                }

                final userType = trainerData['Usertype'];
                if (userType != 'trainer') {
                  return const SizedBox.shrink(); // Skip non-trainer users
                }

                final photoURL = trainerData['photoURL'];
                final trainerName = trainerData['Name'];
                final phoneNumber = trainerData['moblienumber'];

                return _buildTrainerCard(context, trainerUsername, photoURL,
                    trainerName, phoneNumber);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildErrorWidget(String message, int index) {
    return Center(child: Text('$message for trainer at index $index'));
  }

  Widget _buildTrainerCard(BuildContext context, String trainerUsername,
      String photoURL, String trainerName, String phoneNumber) {
    return GestureDetector(
      onTap: () {
        // Handle the tap event to save the selected trainer's username
        _selectTrainer(context, trainerUsername);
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
                trainerName,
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

  void _selectTrainer(BuildContext context, String trainerUsername) async {
    final CollectionReference<Map<String, dynamic>> usersCollection =
        FirebaseFirestore.instance.collection('USERS');

    final clientUsername = globals.UserName;

    try {
      await usersCollection
          .doc(clientUsername)
          .collection("trainer information")
          .doc("trainer information")
          .set({
        'trainer username': trainerUsername,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Trainer selected: $trainerUsername')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting trainer: $e')),
      );
    }
  }
}

import 'package:flutter/material.dart';
import '../../../../../global_variables.dart' as globals;
import '../../../../constants.dart';

class HomeScreenTopImage extends StatelessWidget {
  const HomeScreenTopImage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String greeting = 'Hello, ${globals.Name.split(' ')[0]}!';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 160,
              width: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
            // CircleAvatar(
            //   radius: 70,
            //   backgroundImage: NetworkImage(globals.photoURL),
            //   backgroundColor: kBackgroundColor,
            // ),
            CircleAvatar(
              radius: 70,
              backgroundColor: kBackgroundColor,
              backgroundImage: (globals.photoURL.isNotEmpty)
                  ? NetworkImage(globals.photoURL) as ImageProvider
                  : const AssetImage('assets/images/default_profile.png'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          greeting,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        _buildInfoRow('Phone Number', globals.moblienumber),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}

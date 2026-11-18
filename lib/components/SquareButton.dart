// ignore: file_names
// import 'package:flutter/material.dart';

// class SquareButton extends StatelessWidget {
//   final String text;
//   // ignore: non_constant_identifier_names
//   final String Imageurl;
//   final Color color;
//   final VoidCallback onPressed;

//   const SquareButton({
//     super.key,
//     required this.text,
//     // ignore: non_constant_identifier_names
//     required this.Imageurl,
//     required this.color,
//     required this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 150,
//       width: 70,
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color, // Set your desired color
//           minimumSize: const Size(70, 50), // Set the width and height as needed
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(
//                 10.0), // Adjust the value as needed for rounded corners
//           ),
//         ),
//         child: Column(
//           children: [
//             const SizedBox(height: 10),
//             Center(
//               child: Image.asset(
//                 Imageurl, // Replace with your image path
//                 width: 100, // Adjust width as needed
//                 height: 90, // Adjust height as needed
//                 fit: BoxFit.cover, // Adjust the fit as needed
//               ),
//             ),
//             Text(
//               text,
//               style: const TextStyle(fontSize: 16),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class SquareButton extends StatelessWidget {
  final String text;
  // ignore: non_constant_identifier_names
  final String Imageurl;
  final Color color;
  final VoidCallback onPressed;

  const SquareButton({
    super.key,
    required this.text,
    // ignore: non_constant_identifier_names
    required this.Imageurl,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      width: 70,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color, // Set your desired color
          minimumSize: const Size(70, 50), // Set the width and height as needed
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
                10.0), // Adjust the value as needed for rounded corners
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(
              child: Imageurl.startsWith('http')
                  ? Image.network(
                      Imageurl,
                      width: 100,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // لو رابط النت فشل أو جاب كود خطأ (زي 402)، هيعرض الصورة المحلية بدلاً منها فوراً
                        return Image.asset(
                          'assets/images/default_profile.png',
                          width: 100,
                          height: 90,
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(
                      Imageurl, // مسار الصورة المحلية العادية
                      width: 100, // Adjust width as needed
                      height: 90, // Adjust height as needed
                      fit: BoxFit.cover, // Adjust the fit as needed
                    ),
            ),
            Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

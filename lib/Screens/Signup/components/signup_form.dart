// // ignore_for_file: non_constant_identifier_names, use_key_in_widget_constructors, unnecessary_null_comparison

// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:email_validator/email_validator.dart';
// import 'package:regexpattern/regexpattern.dart';
// import '../../../../components/already_have_an_account_acheck.dart';
// import '../../../../constants.dart';
// import '../../../components/NavigatoFunctions.dart';
// import '../../Login/login_screen.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../../../../global_variables.dart' as globals;
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import '../../../../shared_preferences/shared_preferences.dart';

// class SignUpForm extends StatefulWidget {
//   const SignUpForm({Key? key}) : super(key: key);
//   @override
//   SignUpFormState createState() {
//     return SignUpFormState();
//   }
// }

// XFile? image;
// dynamic pickedFile = Null;

// class SignUpFormState extends State<SignUpForm> {
//   final _NameformKey = GlobalKey<FormState>();
//   final _numberformKey = GlobalKey<FormState>();
//   final _emailformKey = GlobalKey<FormState>();
//   final _passwordformKey = GlobalKey<FormState>();
//   final _repasswordformKey = GlobalKey<FormState>();
//   final _usertypeformKey = GlobalKey<FormState>();

//   String uploadedPhotoUrl = globals.DefaultphotoURL;
//   final CollectionReference USER =
//       FirebaseFirestore.instance.collection('USERS');
//   FirebaseAuth auth = FirebaseAuth.instance;
//   String Autpassword = '';
//   String AutUserName = '';
//   DateTime? selectedDate;

//   String Name = '';
//   String moblienumber = '';
//   String usertype = 'client'; // Default value
//   dynamic AlertDialogMass = '';
//   bool flag = true;
//   bool flag2 = true;
//   bool email_notfound = false;
//   Uint8List WebImage = Uint8List(0);

//   Future<UserCredential?> signInWithEmailAndPassword(
//       String email, String password) async {
//     try {
//       UserCredential userCredential = await FirebaseAuth.instance
//           .signInWithEmailAndPassword(email: email, password: password);
//       return userCredential;
//     } on FirebaseAuthException catch (e) {
//       if (e.code == 'user-not-found') {
//         print('No user found for that email.');
//       } else if (e.code == 'wrong-password') {
//         print('Wrong password provided for that user.');
//       }
//       return null;
//     }
//   }

//   Future<UserCredential?> createUserWithEmailAndPassword(
//       String email, String password) async {
//     try {
//       UserCredential userCredential =
//           await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       return userCredential;
//     } on FirebaseAuthException catch (e) {
//       if (e.code == 'weak-password') {
//         print('The password provided is too weak.');
//         setState(() {
//           AlertDialogMass = e.code;
//         });
//       } else {
//         print('The account already exists for that email.');
//         setState(() {
//           AlertDialogMass = e.code;
//         });
//       }
//       // Handle other FirebaseAuthException cases if needed.

//       return null; // Return null in case of an error.
//     } catch (e) {
//       print('Error: $e');
//       setState(() {
//         AlertDialogMass = e.toString();
//       });

//       return null; // Return null in case of an error.
//     }
//   }

//   Future<void> delayFunction(int seconds) {
//     return Future.delayed(Duration(milliseconds: seconds));
//   }

//   Future<void> sendData() async {
//     UserCredential? userCredential =
//         await createUserWithEmailAndPassword(AutUserName, Autpassword);
//     await delayFunction(5); // This will add a 5-second delay
//     if (userCredential != null) {
//       UserCredential? signInResult =
//           await signInWithEmailAndPassword(AutUserName, Autpassword);
//       await delayFunction(5); // This will add a 5-second delay
//       if (signInResult != null) {
//         globals.login = true;
//         await getsendUser();
//       }
//     }
//   }

//   FirebaseAuth userCredential = FirebaseAuth.instance;
//   File? _profileImage;
//   FirebaseFirestore db = FirebaseFirestore.instance;
//   String password = '';
//   bool ispushed = false;
//   bool isnew = false;
//   Future<void> _selectImage(BuildContext context) async {
//     if (!kIsWeb) {
//       final picker = ImagePicker();
//       pickedFile = await picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) {
//         final pickedImage = File(pickedFile.path);
//         setState(() {
//           _profileImage = File(pickedImage.path);
//         });
//       }
//     } else if (kIsWeb) {
//       final picker = ImagePicker();
//       image = await picker.pickImage(source: ImageSource.gallery);
//       if (image != null) {
//         var f = await image!.readAsBytes();
//         setState(() {
//           WebImage = f;
//           _profileImage = File('a');
//         });
//       }
//     }
//   }

//   Future<void> uploadImageToStorage(dynamic pickedFile) async {
//     FirebaseStorage firebaseStorage = FirebaseStorage.instance;
//     if (kIsWeb) {
//       Reference reference =
//           firebaseStorage.ref().child('USERS/Profile Pictures/$AutUserName');
//       await reference
//           .putData(
//         await pickedFile!.readAsBytes(),
//         SettableMetadata(contentType: 'image/jpeg'),
//       )
//           .whenComplete(() async {
//         await reference.getDownloadURL().then((value) {
//           uploadedPhotoUrl = value;
//           if (kDebugMode) {
//             print(uploadedPhotoUrl);
//           }
//         });
//       });
//     } else {
//       try {
//         Reference reference =
//             firebaseStorage.ref().child('USERS/Profile Pictures/$AutUserName');
//         TaskSnapshot snapshot = await reference.putFile(File(pickedFile!.path));

//         if (snapshot.state == TaskState.success) {
//           uploadedPhotoUrl = await snapshot.ref.getDownloadURL();
//           if (kDebugMode) {
//             print(uploadedPhotoUrl);
//           }
//         }
//       } catch (e) {
//         if (kDebugMode) {
//           print('Error uploading image to Firebase Storage: $e');
//         }
//       }
//     }
//   }

//   Future<void> addUser() async {
//     try {
//       await USER
//           .doc(AutUserName.toLowerCase())
//           .collection("EssentialData")
//           .doc("userInformation")
//           .set({
//         "Name": Name,
//         "moblienumber": moblienumber,
//         "Password": Autpassword,
//         "photoURL": uploadedPhotoUrl,
//         "Usertype": usertype,
//       });
//       await USER.doc(AutUserName.toLowerCase()).set({
//         "state": "Active",
//       });
//       // Update global variables
//       globals.Name = Name;
//       globals.moblienumber = moblienumber;
//       globals.UserName = AutUserName.toLowerCase();
//       globals.password = Autpassword;
//       globals.photoURL = uploadedPhotoUrl;
//       globals.Usertype = usertype;
//       flag = false;
//     } catch (error) {
//       // Handle errors here
//       print("Error adding user: $error");
//     }
//   }

//   Future<void> getsendUser() async {
//     try {
//       DocumentSnapshot doc = await USER
//           .doc(AutUserName)
//           .collection("EssentialData")
//           .doc("userInformation")
//           .get();

//       if (doc.exists) {
//         flag = false;
//       } else {
//         // if (kIsWeb) {
//         //   if (image != null) {
//         //     await uploadImageToStorage(image);
//         //   } else {
//         //     uploadedPhotoUrl = globals.DefaultphotoURL;
//         //   }
//         // } else if (!kIsWeb) {
//         //   if (pickedFile != null) {
//         //     await uploadImageToStorage(pickedFile);
//         //   } else {
//         //     uploadedPhotoUrl = globals.DefaultphotoURL;
//         //   }
//         // }
//         if (kIsWeb) {
//           if (image != null) {
//             await uploadImageToStorage(image);
//           } else {
//             uploadedPhotoUrl =
//                 'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png'; // استخدم رابط صورة افتراضية جاهز ومستقر
//           }
//         } else if (!kIsWeb) {
//           if (pickedFile != null) {
//             await uploadImageToStorage(pickedFile);
//           } else {
//             uploadedPhotoUrl =
//                 'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png'; // نفس الرابط الآمن للموبايل
//           }
//         }
//         await addUser();
//         popdialog();
//         // ignore: use_build_context_synchronously
//         NavigatohomeForUser(context);
//         if (isnew && !ispushed) {
//           ispushed = true;
//         }
//       }
//     } catch (error) {
//       print("Error getting and sending user: $error");
//     }
//   }

//   TextEditingController usernameController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   TextEditingController repasswordController = TextEditingController();
//   TextEditingController mobilenumberController = TextEditingController();
//   TextEditingController nameController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     isnew = false;
//     ispushed = false;
//     email_notfound = false;

//     Widget buildProfileImage(BuildContext context) {
//       return Center(
//         child: InkWell(
//           onTap: () {
//             _selectImage(context);
//           },
//           child: Container(
//             height: 200,
//             width: 200,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               image: _profileImage != null
//                   ? kIsWeb
//                       ? DecorationImage(
//                           image: MemoryImage(
//                               WebImage), // Assuming WebImage is a Uint8List or similar
//                           fit: BoxFit.fill,
//                         )
//                       : DecorationImage(
//                           image: FileImage(_profileImage!),
//                           fit: BoxFit.fill,
//                         )
//                   : const DecorationImage(
//                       image:
//                           AssetImage('assets/images/default_profile_image.png'),
//                       fit: BoxFit.fill,
//                     ),
//             ),
//           ),
//         ),
//       );
//     }

//     return Form(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           buildProfileImage(context),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _NameformKey,
//               child: TextFormField(
//                 keyboardType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 cursorColor: kPrimaryColor,
//                 controller: nameController,
//                 onChanged: (value) {
//                   _NameformKey.currentState!.validate();
//                   Name = value;
//                 },
//                 validator: (value) {
//                   return _NameValid(value!);
//                 },
//                 decoration: const InputDecoration(
//                   hintText: "Your Name",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.person),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _numberformKey,
//               child: TextFormField(
//                 keyboardType: TextInputType.number,
//                 textInputAction: TextInputAction.done,
//                 cursorColor: kPrimaryColor,
//                 controller: mobilenumberController,
//                 onChanged: (value) {
//                   _numberformKey.currentState!.validate();
//                   moblienumber = value;
//                 },
//                 validator: (value) {
//                   return _MobileNumberValid(value!);
//                 },
//                 decoration: const InputDecoration(
//                   hintText: "Your Mobile Number",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.mobile_screen_share_outlined),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _emailformKey,
//               child: TextFormField(
//                 keyboardType: TextInputType.emailAddress,
//                 textInputAction: TextInputAction.next,
//                 onChanged: (value) {
//                   _emailformKey.currentState!.validate();
//                   AutUserName = value;
//                 },
//                 validator: (value) {
//                   return _EmailValid(value!);
//                 },
//                 cursorColor: kPrimaryColor,
//                 controller: usernameController,
//                 decoration: const InputDecoration(
//                   hintText: "Your email",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.email),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _passwordformKey,
//               child: TextFormField(
//                 keyboardType: TextInputType.visiblePassword,
//                 textInputAction: TextInputAction.done,
//                 obscureText: true,
//                 onChanged: (value) {
//                   password = value;
//                   Autpassword = value;
//                   _passwordformKey.currentState!.validate();
//                   _repasswordformKey.currentState!.validate();
//                 },
//                 validator: (value) {
//                   return _passwordValid(value!);
//                 },
//                 cursorColor: kPrimaryColor,
//                 controller: passwordController,
//                 decoration: const InputDecoration(
//                   hintText: "Your password",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.lock),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _repasswordformKey,
//               child: TextFormField(
//                 textInputAction: TextInputAction.done,
//                 obscureText: true,
//                 cursorColor: kPrimaryColor,
//                 controller: repasswordController,
//                 onChanged: (value) {
//                   _repasswordformKey.currentState!.validate();
//                 },
//                 validator: (value) {
//                   return _repasswordValid(value!, password);
//                 },
//                 decoration: const InputDecoration(
//                   hintText: "Re Enter Password",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.lock),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: defaultPadding),
//             child: Form(
//               key: _usertypeformKey,
//               child: DropdownButtonFormField<String>(
//                 value: usertype,
//                 onChanged: (String? newValue) {
//                   setState(() {
//                     usertype = newValue!;
//                   });
//                 },
//                 decoration: const InputDecoration(
//                   hintText: "Select Usertype",
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.all(defaultPadding),
//                     child: Icon(Icons.person_outline),
//                   ),
//                 ),
//                 items: <String>['client', 'trainer']
//                     .map<DropdownMenuItem<String>>((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Text(value),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//           const SizedBox(height: defaultPadding / 2),
//           ElevatedButton(
//             onPressed: () async {
//               flag = true;
//               flag2 = true;
//               email_notfound = false;
//               _NameformKey.currentState!.validate();
//               _numberformKey.currentState!.validate();
//               _emailformKey.currentState!.validate();
//               _passwordformKey.currentState!.validate();
//               _repasswordformKey.currentState!.validate();
//               _usertypeformKey.currentState!.validate();
//               if (_NameformKey.currentState!.validate() &&
//                   _numberformKey.currentState!.validate() &&
//                   _emailformKey.currentState!.validate() &&
//                   _passwordformKey.currentState!.validate() &&
//                   _repasswordformKey.currentState!.validate() &&
//                   _usertypeformKey.currentState!.validate()) {
//                 showDialog(
//                   context: context,
//                   builder: (BuildContext context) {
//                     return const Center(child: CircularProgressIndicator());
//                   },
//                 );
//                 setState(() {
//                   AlertDialogMass = 'Welcome';
//                 });

//                 isnew = false;
//                 ispushed = false;
//                 if (globals.login == true) {
//                   while (flag2 == true) {
//                     await FirebaseAuth.instance.signOut();
//                     FirebaseAuth.instance
//                         .authStateChanges()
//                         .listen((User? user) {
//                       if (user != null) {
//                         flag2 = true;
//                       } else {
//                         flag2 = false;
//                         globals.login = false;
//                       }
//                     });
//                   }
//                 }
//                 await sendData();
//                 await setSharedVariable();
//                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//                   backgroundColor: kPrimaryColor,
//                   content: Text(AlertDialogMass),
//                 ));
//               }
//             },
//             child: Text("Sign Up".toUpperCase()),
//           ),
//           const SizedBox(height: defaultPadding),
//           AlreadyHaveAnAccountCheck(
//             login: false,
//             press: () {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) {
//                     return const LoginScreen();
//                   },
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   void popdialog() {
//     Navigator.of(context, rootNavigator: true).pop('dialog');
//   }
// }

// String? _MobileNumberValid(String phoneNumber) {
//   String regexPattern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
//   var regExp = RegExp(regexPattern);
//   if (phoneNumber.isEmpty) {
//     return 'Please enter your number';
//   } else {
//     if (regExp.hasMatch(phoneNumber) && phoneNumber.length == 11) {
//       return null;
//     } else {
//       return 'Mobile Number is Not Correct';
//     }
//   }
// }

// String? _NameValid(String name) {
//   if (name.isEmpty) {
//     return 'Please enter your Name';
//   } else {
//     if (name.length < 3) {
//       return 'Name must be more than 2 charater';
//     } else {
//       return null;
//     }
//   }
// }

// String? _EmailValid(String email) {
//   if (email.isEmpty) {
//     return 'Please enter your email';
//   } else {
//     if (!EmailValidator.validate(email)) {
//       return 'Email is Not Correct';
//     } else {
//       return null;
//     }
//   }
// }

// String? _passwordValid(String password) {
//   if (password.isEmpty) {
//     return 'Please enter your password';
//   } else {
//     if (!password.isPasswordHard()) {
//       return 'Password must contain atleast 8 characters and must contain:\nnumbers\nuppercase letters\nlowecase letters\nspecial characters';
//     } else {
//       return null;
//     }
//   }
// }

// String? _repasswordValid(String repassword, String password) {
//   if (repassword.isEmpty) {
//     return 'Please Re-enter your password';
//   } else {
//     if (repassword != password) {
//       return 'Re-enterd password is not correct';
//     } else {
//       return null;
//     }
//   }
// }

// ignore_for_file: non_constant_identifier_names, use_key_in_widget_constructors, unnecessary_null_comparison

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';
import 'package:regexpattern/regexpattern.dart';
import '../../../../components/already_have_an_account_acheck.dart';
import '../../../../constants.dart';
import '../../../components/NavigatoFunctions.dart';
import '../../Login/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../global_variables.dart' as globals;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../shared_preferences/shared_preferences.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({Key? key}) : super(key: key);
  @override
  SignUpFormState createState() {
    return SignUpFormState();
  }
}

XFile? image;
dynamic pickedFile = Null;

class SignUpFormState extends State<SignUpForm> {
  final _NameformKey = GlobalKey<FormState>();
  final _numberformKey = GlobalKey<FormState>();
  final _emailformKey = GlobalKey<FormState>();
  final _passwordformKey = GlobalKey<FormState>();
  final _repasswordformKey = GlobalKey<FormState>();
  final _usertypeformKey = GlobalKey<FormState>();

  // استخدام رابط آمن ومباشر لتجنب أخطاء 402 التالفة
  String uploadedPhotoUrl =
      'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';

  final CollectionReference USER =
      FirebaseFirestore.instance.collection('USERS');
  FirebaseAuth auth = FirebaseAuth.instance;
  String Autpassword = '';
  String AutUserName = '';
  DateTime? selectedDate;

  String Name = '';
  String moblienumber = '';
  String usertype = 'client'; // Default value
  dynamic AlertDialogMass = '';
  bool flag = true;
  bool flag2 = true;
  bool email_notfound = false;
  Uint8List WebImage = Uint8List(0);

  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        print('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        print('Wrong password provided for that user.');
      }
      return null;
    }
  }

  Future<UserCredential?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        print('The password provided is too weak.');
        setState(() {
          AlertDialogMass = e.code;
        });
      } else {
        print('The account already exists for that email.');
        setState(() {
          AlertDialogMass = e.code;
        });
      }
      return null;
    } catch (e) {
      print('Error: $e');
      setState(() {
        AlertDialogMass = e.toString();
      });
      return null;
    }
  }

  Future<void> delayFunction(int seconds) {
    return Future.delayed(Duration(milliseconds: seconds));
  }

  Future<void> sendData() async {
    UserCredential? userCredential =
        await createUserWithEmailAndPassword(AutUserName, Autpassword);
    await delayFunction(5);
    if (userCredential != null) {
      UserCredential? signInResult =
          await signInWithEmailAndPassword(AutUserName, Autpassword);
      await delayFunction(5);
      if (signInResult != null) {
        globals.login = true;
        await getsendUser();
      }
    }
  }

  FirebaseAuth userCredential = FirebaseAuth.instance;
  File? _profileImage;
  FirebaseFirestore db = FirebaseFirestore.instance;
  String password = '';
  bool ispushed = false;
  bool isnew = false;

  Future<void> _selectImage(BuildContext context) async {
    if (!kIsWeb) {
      final picker = ImagePicker();
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final pickedImage = File(pickedFile.path);
        setState(() {
          _profileImage = File(pickedImage.path);
        });
      }
    } else if (kIsWeb) {
      final picker = ImagePicker();
      image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        var f = await image!.readAsBytes();
        setState(() {
          WebImage = f;
          _profileImage = File('a');
        });
      }
    }
  }

  Future<void> uploadImageToStorage(dynamic pickedFile) async {
    FirebaseStorage firebaseStorage = FirebaseStorage.instance;
    if (kIsWeb) {
      Reference reference =
          firebaseStorage.ref().child('USERS/Profile Pictures/$AutUserName');
      await reference
          .putData(
        await pickedFile!.readAsBytes(),
        SettableMetadata(contentType: 'image/jpeg'),
      )
          .whenComplete(() async {
        await reference.getDownloadURL().then((value) {
          uploadedPhotoUrl = value;
          if (kDebugMode) {
            print(uploadedPhotoUrl);
          }
        });
      });
    } else {
      try {
        Reference reference =
            firebaseStorage.ref().child('USERS/Profile Pictures/$AutUserName');
        TaskSnapshot snapshot = await reference.putFile(File(pickedFile!.path));

        if (snapshot.state == TaskState.success) {
          uploadedPhotoUrl = await snapshot.ref.getDownloadURL();
          if (kDebugMode) {
            print(uploadedPhotoUrl);
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error uploading image to Firebase Storage: $e');
        }
      }
    }
  }

  Future<void> addUser() async {
    try {
      await USER
          .doc(AutUserName.toLowerCase())
          .collection("EssentialData")
          .doc("userInformation")
          .set({
        "Name": Name,
        "moblienumber": moblienumber,
        "Password": Autpassword,
        "photoURL": uploadedPhotoUrl,
        "Usertype": usertype,
      });
      await USER.doc(AutUserName.toLowerCase()).set({
        "state": "Active",
      });

      // Update global variables
      globals.Name = Name;
      globals.moblienumber = moblienumber;
      globals.UserName = AutUserName.toLowerCase();
      globals.password = Autpassword;
      globals.photoURL = uploadedPhotoUrl;
      globals.Usertype = usertype;
      flag = false;
    } catch (error) {
      print("Error adding user: $error");
    }
  }

  Future<void> getsendUser() async {
    try {
      DocumentSnapshot doc = await USER
          .doc(AutUserName)
          .collection("EssentialData")
          .doc("userInformation")
          .get();

      if (doc.exists) {
        flag = false;
      } else {
        if (kIsWeb) {
          if (image != null) {
            await uploadImageToStorage(image);
          } else {
            uploadedPhotoUrl =
                'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';
          }
        } else if (!kIsWeb) {
          if (pickedFile != null) {
            await uploadImageToStorage(pickedFile);
          } else {
            uploadedPhotoUrl =
                'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';
          }
        }
        await addUser();
        popdialog();
        // ignore: use_build_context_synchronously
        NavigatohomeForUser(context);
        if (isnew && !ispushed) {
          ispushed = true;
        }
      }
    } catch (error) {
      print("Error getting and sending user: $error");
    }
  }

  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController repasswordController = TextEditingController();
  TextEditingController mobilenumberController = TextEditingController();
  TextEditingController nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    isnew = false;
    ispushed = false;
    email_notfound = false;

    Widget buildProfileImage(BuildContext context) {
      return Center(
        child: InkWell(
          onTap: () {
            _selectImage(context);
          },
          child: Container(
            height: 200,
            width: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: _profileImage != null
                  ? kIsWeb
                      ? DecorationImage(
                          image: MemoryImage(WebImage),
                          fit: BoxFit.fill,
                        )
                      : DecorationImage(
                          image: FileImage(_profileImage!),
                          fit: BoxFit.fill,
                        )
                  : const DecorationImage(
                      image: NetworkImage(
                          'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png'),
                      fit: BoxFit.fill,
                    ),
            ),
          ),
        ),
      );
    }

    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildProfileImage(context),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _NameformKey,
              child: TextFormField(
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                cursorColor: kPrimaryColor,
                controller: nameController,
                onChanged: (value) {
                  _NameformKey.currentState!.validate();
                  Name = value;
                },
                validator: (value) {
                  return _NameValid(value!);
                },
                decoration: const InputDecoration(
                  hintText: "Your Name",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.person),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _numberformKey,
              child: TextFormField(
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                cursorColor: kPrimaryColor,
                controller: mobilenumberController,
                onChanged: (value) {
                  _numberformKey.currentState!.validate();
                  moblienumber = value;
                },
                validator: (value) {
                  return _MobileNumberValid(value!);
                },
                decoration: const InputDecoration(
                  hintText: "Your Mobile Number",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.mobile_screen_share_outlined),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _emailformKey,
              child: TextFormField(
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  _emailformKey.currentState!.validate();
                  AutUserName = value;
                },
                validator: (value) {
                  return _EmailValid(value!);
                },
                cursorColor: kPrimaryColor,
                controller: usernameController,
                decoration: const InputDecoration(
                  hintText: "Your email",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.email),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _passwordformKey,
              child: TextFormField(
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                obscureText: true,
                onChanged: (value) {
                  password = value;
                  Autpassword = value;
                  _passwordformKey.currentState!.validate();
                  _repasswordformKey.currentState!.validate();
                },
                validator: (value) {
                  return _passwordValid(value!);
                },
                cursorColor: kPrimaryColor,
                controller: passwordController,
                decoration: const InputDecoration(
                  hintText: "Your password",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.lock),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _repasswordformKey,
              child: TextFormField(
                textInputAction: TextInputAction.done,
                obscureText: true,
                cursorColor: kPrimaryColor,
                controller: repasswordController,
                onChanged: (value) {
                  _repasswordformKey.currentState!.validate();
                },
                validator: (value) {
                  return _repasswordValid(value!, password);
                },
                decoration: const InputDecoration(
                  hintText: "Re Enter Password",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.lock),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: Form(
              key: _usertypeformKey,
              child: DropdownButtonFormField<String>(
                value: usertype,
                onChanged: (String? newValue) {
                  setState(() {
                    usertype = newValue!;
                  });
                },
                decoration: const InputDecoration(
                  hintText: "Select Usertype",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.person_outline),
                  ),
                ),
                items: <String>['client', 'trainer']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          ElevatedButton(
            onPressed: () async {
              flag = true;
              flag2 = true;
              email_notfound = false;
              _NameformKey.currentState!.validate();
              _numberformKey.currentState!.validate();
              _emailformKey.currentState!.validate();
              _passwordformKey.currentState!.validate();
              _repasswordformKey.currentState!.validate();
              _usertypeformKey.currentState!.validate();
              if (_NameformKey.currentState!.validate() &&
                  _numberformKey.currentState!.validate() &&
                  _emailformKey.currentState!.validate() &&
                  _passwordformKey.currentState!.validate() &&
                  _repasswordformKey.currentState!.validate() &&
                  _usertypeformKey.currentState!.validate()) {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return const Center(child: CircularProgressIndicator());
                  },
                );
                setState(() {
                  AlertDialogMass = 'Welcome';
                });

                isnew = false;
                ispushed = false;
                if (globals.login == true) {
                  while (flag2 == true) {
                    await FirebaseAuth.instance.signOut();
                    FirebaseAuth.instance
                        .authStateChanges()
                        .listen((User? user) {
                      if (user != null) {
                        flag2 = true;
                      } else {
                        flag2 = false;
                        globals.login = false;
                      }
                    });
                  }
                }
                await sendData();
                await setSharedVariable();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  backgroundColor: kPrimaryColor,
                  content: Text(AlertDialogMass),
                ));
              }
            },
            child: Text("Sign Up".toUpperCase()),
          ),
          const SizedBox(height: defaultPadding),
          AlreadyHaveAnAccountCheck(
            login: false,
            press: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const LoginScreen();
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void popdialog() {
    Navigator.of(context, rootNavigator: true).pop('dialog');
  }
}

String? _MobileNumberValid(String phoneNumber) {
  String regexPattern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
  var regExp = RegExp(regexPattern);
  if (phoneNumber.isEmpty) {
    return 'Please enter your number';
  } else {
    if (regExp.hasMatch(phoneNumber) && phoneNumber.length == 11) {
      return null;
    } else {
      return 'Mobile Number is Not Correct';
    }
  }
}

String? _NameValid(String name) {
  if (name.isEmpty) {
    return 'Please enter your Name';
  } else {
    if (name.length < 3) {
      return 'Name must be more than 2 charater';
    } else {
      return null;
    }
  }
}

String? _EmailValid(String email) {
  if (email.isEmpty) {
    return 'Please enter your email';
  } else {
    if (!EmailValidator.validate(email)) {
      return 'Email is Not Correct';
    } else {
      return null;
    }
  }
}

String? _passwordValid(String password) {
  if (password.isEmpty) {
    return 'Please enter your password';
  } else {
    if (!password.isPasswordHard()) {
      return 'Password must contain atleast 8 characters and must contain:\nnumbers\nuppercase letters\nlowecase letters\nspecial characters';
    } else {
      return null;
    }
  }
}

String? _repasswordValid(String repassword, String password) {
  if (repassword.isEmpty) {
    return 'Please Re-enter your password';
  } else {
    if (repassword != password) {
      return 'Re-enterd password is not correct';
    } else {
      return null;
    }
  }
}

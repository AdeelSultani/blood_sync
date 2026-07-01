import 'package:blood_sync/auth/login.dart';
import 'package:blood_sync/auth/signup_donor.dart';
import 'package:blood_sync/auth/signup_hospital.dart';
import 'package:blood_sync/auth/signup_patient.dart';
import 'package:blood_sync/auth/signup_role_screen.dart';
import 'package:blood_sync/firebase_options.dart';
import 'package:blood_sync/providers/auth_provider.dart';
import 'package:blood_sync/views/patients/patient_dashboard.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 800),

      minTextAdapt: true,

      splitScreenMode: true,

      builder: (context, child) {
        return MaterialApp(
          title: 'Blood Sync',

          debugShowCheckedModeBanner: false,

          initialRoute: '/LoginScreen',

          routes: {
            "/LoginScreen": (context) =>const LoginScreen(),

            '/signupPatient': (context) =>const  SignupPatient(),
            '/Patientdashboard': (context) =>const  PatientDashboard(),

            '/signupHospital': (context) =>const SignupHospital(),

            '/signupDonor': (context) =>const SignupDonor(),

            '/signupRole': (context) =>const SignupRoleScreen(),
          },
        );
      },
    );
  }
}

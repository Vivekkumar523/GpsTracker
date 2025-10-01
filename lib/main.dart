import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trackerapp/pdfviewr/user_info.dart';
import 'package:trackerapp/user_login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Location Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: UserLogin(),

      // PermissionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

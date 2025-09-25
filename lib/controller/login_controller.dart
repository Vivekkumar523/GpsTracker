import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackerapp/network/api_services.dart';
import 'package:trackerapp/home_screen.dart';

class LoginController extends GetxController {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  SharedPreferences? prefs;
  bool isLoading = false;

  setUserId() {
    emailCtrl.text = "NAV1003";
    passCtrl.text = "Pp@1234567";
  }

  userLogin() async {
    isLoading = true;
    update();
    Map<String, dynamic> map = {
      "email": emailCtrl.text,
      "password": passCtrl.text,
      "lng": 103.809024,
      "lat": 1.3565952,
      "browser_id": 3417089516,
    };
    prefs = await SharedPreferences.getInstance();
    await ApiServices().userLogin(map).then((value) {
      if (value.success == true) {
        prefs!.setString("token", value.data!.token!);
        Get.snackbar(
          "Login Successful",
          value.message!,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.to(() => const HomeScreen());
        // sendLocationData();
      } else {
        Get.snackbar(
          "Error",
          value.message!,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    });
    isLoading = false;
    update();
  }

  Future<bool> sendLocationData(int userId, double lat, double lng) async {
    try {
      Map map = {
        "user_id": userId,
        "lat": lat,
        "lng": lng,
      };

      print('LoginController: Sending location data: $map');

      final response = await ApiServices().getLoaction(map);

      if (response.success == true) {
        print('LoginController: Location data sent successfully');
        return true;
      } else {
        print(
            'LoginController: API returned success=false: ${response.message ?? "Unknown error"}');
        return false;
      }
    } catch (e) {
      print('LoginController: Error sending location data: $e');
      return false;
    }
  }
}

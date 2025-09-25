import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackerapp/model/location_response.dart';
import 'package:trackerapp/model/login_response.dart';
import 'package:trackerapp/network/url.dart';

class ApiServices {
  var url;
  var response;
  SharedPreferences? preferences;

  Map<String, String> headersWithoutToken = {
    'Content-type': 'application/json',
  };
  Map<String, String> headersWithToken(token) => {
    'Content-type': 'application/json',
    'Authorization': "Bearer $token",
  };
  getToken() async {
    preferences = await SharedPreferences.getInstance();
    return preferences!.getString("token");
  }

  Future<LoginResponse> userLogin(Map<String, dynamic> map) async {
    final url = Uri.parse(EndPoint().loginUser);

    response = await http.post(
      url,
      body: jsonEncode(map),
      headers: headersWithoutToken,
    );

    return LoginResponse.fromJson(jsonDecode(response.body));
  }

  Future<LocationResponse> getLoaction(map) async {
    final url = Uri.parse(EndPoint().getLocation);
    response = await http.post(
      url,
      body: jsonEncode(map),
      headers: headersWithToken(await getToken()),
    );
    return LocationResponse.fromJson(jsonDecode(response.body.toString()));
  }
}

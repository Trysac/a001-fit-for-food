import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fit_for_food_flutter_project/data/backend_config.dart';

class AuthServices extends ChangeNotifier {
  final String _baseURL = 'identitytoolkit.googleapis.com';
  // Firebase Web API key, provided at build time (see BackendConfig)
  final String _firebaseToken = BackendConfig.firebaseWebApiKey;
  // LIBRERÍA para almacenar token
  final storage = FlutterSecureStorage();
  //LOGIN
  Future<String?> login(String email, String password) async {
    final Map<String, dynamic> authData = {
      'email': email,
      'password': password,
      'returnSecureToken': true
    };
    final url = Uri.https(
        _baseURL, 'v1/accounts:signInWithPassword', {'key': _firebaseToken});

    final resp = await http.post(url, body: json.encode(authData));
    final Map<String, dynamic> decodeResp = json.decode(resp.body);
    debugPrint('AUTH SERVICES: Login');
    debugPrint('$decodeResp');
    if (decodeResp.containsKey('idToken')) {
      // Token: hay que guardarlo en lugar seguro
      // Write value
      await storage.write(key: 'token', value: decodeResp['idToken']);
      debugPrint("SERVICES/AUTH SERVICES: Token : ${storage.read(key: 'token')}");
      // Write value
      await storage.write(key: 'idusuario', value: decodeResp['localId']);
      debugPrint(
          "SERVICES/AUTH SERVICES: LocalID : ${storage.read(key: 'idusuario')}");
      //decodeResp['idToken']
      return null;
    } else {
      return decodeResp['error']['message'];
    }
  }

  // verificar si hay TOKEN (si o si se devolverá string)
  Future<String> readToken() async {
    return await storage.read(key: 'token') ?? '';
  }
}

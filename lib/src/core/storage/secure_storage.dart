import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {

  static const storage =
      FlutterSecureStorage();

  static Future<void> saveToken(
      String token) async {

    await storage.write(
      key: 'jwt_token',
      value: token,
    );
  }

  static Future<String?> getToken() async {

    return await storage.read(
      key: 'jwt_token',
    );
  }

  static Future<void> deleteToken() async {

    await storage.delete(
      key: 'jwt_token',
    );
  }

  static Future<void> clearAll() async {

    await storage.deleteAll();
  }
}
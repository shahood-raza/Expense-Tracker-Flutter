import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final String baseUrl = "https://expense-tracker-backend-black-beta.vercel.app/api/auth";
  final storage = const FlutterSecureStorage();

  // 1. SIGNUP FUNCTION (Ab ye Name bhi lega)
  Future<bool> signup(String name, String email, String password) async {
    try {
      print("Connecting to: $baseUrl/signup");
      final response = await http.post(
        Uri.parse('$baseUrl/signup'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,      // Naya field
          "email": email, 
          "password": password
        }),
      ).timeout(const Duration(seconds: 10));

      print("Signup Response: ${response.statusCode}");
      return response.statusCode == 200;
    } catch (e) {
      print("Signup Error: $e");
      return false;
    }
  }

  // 2. VERIFY OTP FUNCTION (Ye naya function hai jo error khatam karega)
  Future<bool> verifyOTP(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "otp": otp
        }),
      );

      print("Verify OTP Response: ${response.statusCode}");
      return response.statusCode == 200;
    } catch (e) {
      print("Verify OTP Error: $e");
      return false;
    }
  }

  // 3. LOGIN FUNCTION
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Token, Email aur Name teeno save karein
        await storage.write(key: 'token', value: data['token']);      
        await storage.write(key: 'email', value: data['user']['email']);
        await storage.write(key: 'name', value: data['user']['name']); 
        
        print("Login Success: All user data saved.");
        return true;
      } else {
        print("Login Failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // 4. LOGOUT FUNCTION
  Future<void> logout() async {
    try {
      await storage.delete(key: 'token');
      await storage.delete(key: 'email');
      await storage.delete(key: 'name');
      print("Logged out successfully.");
    } catch (e) {
      print("Logout Error: $e");
    }
  }
}
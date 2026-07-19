import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  // Dynamically resolves the backend host address depending on the runtime platform.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    try {
      if (Platform.isAndroid) {
        // Android emulator loopback to host machine
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {}
    return 'http://localhost:8000';
  }

  /// Sends the camera snapshot bytes to the liveness verification endpoint.
  static Future<Map<String, dynamic>> verifyLiveness(List<int> imageBytes) async {
    try {
      final uri = Uri.parse('$baseUrl/verify_liveness');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: 'frame.jpg',
        ),
      );
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "verified": false,
          "message": "Server returned status code ${response.statusCode}"
        };
      }
    } catch (e) {
      return {
        "verified": false,
        "message": "Connection error: Make sure the FastAPI server is running."
      };
    }
  }

  /// Sends user response for the current onboarding step and gets the next step.
  static Future<Map<String, dynamic>> getOnboardingMessage(int step, String? userInput) async {
    try {
      final uri = Uri.parse('$baseUrl/onboarding_chat');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'step': step, 'user_input': userInput}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception("Failed onboarding step");
    } catch (e) {
      return {
        "message": "Failed to connect to Matchmaker server.",
        "step": step,
        "is_completed": false
      };
    }
  }

  /// Fetches mock dating profiles from the backend.
  static Future<List<dynamic>> getProfiles() async {
    try {
      final uri = Uri.parse('$baseUrl/profiles');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Requests a personalized conversation starter from the backend.
  static Future<String> generateIcebreaker(String name, String bio) async {
    try {
      final uri = Uri.parse('$baseUrl/generate_icebreaker');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'match_name': name, 'match_bio': bio}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['icebreaker'] ?? "Hey! Ready to break the ice?";
      }
      return "Hey! Let's get to know each other.";
    } catch (e) {
      return "Hey! What's up?";
    }
  }
}

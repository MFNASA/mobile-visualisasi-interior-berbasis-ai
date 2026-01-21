import 'package:dio/dio.dart';

class ProfileService {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://yarely-semidefensive-jordan.ngrok-free.dev/api';

  Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/profile',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile(
    String token,
    String name,
    String email, {
    String? newPassword,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
      };

      if (newPassword != null && newPassword.isNotEmpty) {
        data['new_password'] = newPassword;
      }

      await _dio.post(
        '$_baseUrl/profile/update',
        data: data,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );
    } catch (e) {
      rethrow;
    }
  }
}

import 'package:dio/dio.dart';

class ChatbotService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://yarely-semidefensive-jordan.ngrok-free.dev/api',
      connectTimeout: const Duration(minutes: 5),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(minutes: 5),
    ),
  );

  Future<String> sendMessage(String token, String message) async {
    try {
      final response = await _dio.post(
        '/chat',
        data: {
          "message": message,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      return response.data['reply'];
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception("⏳ Server terlalu lama merespon (timeout)");
      }
      throw Exception("Gagal terhubung ke server");
    }
  }
}

import 'package:dio/dio.dart';

class ResultService {
  static final Dio _dio = Dio();

  static const String baseUrl =
      "https://yarely-semidefensive-jordan.ngrok-free.dev";

  static Future<bool> sendFeedback({
    required String token,
    required String content,
    required int starRating,
  }) async {
    try {
      print("🚀 SEND FEEDBACK");
      print("TOKEN: $token");
      print("CONTENT: $content");
      print("STAR: $starRating");

      final res = await _dio.post(
        "$baseUrl/api/feedback",
        data: {
          "content": content,
          "star_rating": starRating,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token", // coba JWT kalau perlu
            "Content-Type": "application/json",
          },
        ),
      );

      print("✅ STATUS: ${res.statusCode}");
      print("✅ DATA: ${res.data}");

      return res.statusCode == 200;
    } on DioException catch (e) {
      print("❌ ERROR API");
      print("STATUS: ${e.response?.statusCode}");
      print("DATA: ${e.response?.data}");
      print("MSG: ${e.message}");
      return false;
    }
  }
}

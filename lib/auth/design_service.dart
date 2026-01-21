import 'dart:io';
import 'package:dio/dio.dart';

class DesignService {
  final Dio _dio = Dio();
  // Pastikan baseUrl berhenti di /api
  final String _baseUrl = 'https://yarely-semidefensive-jordan.ngrok-free.dev/api';

  Future<dynamic> generateInterior({
    required String token,
    required File image,
    required String panjang,
    required String lebar,
    required String tinggi,
    required String jenisRuangan,
    required String style,
  }) async {
    try {
      // Pastikan nama key ('image', 'room_type', 'style') 
      // Sesuai dengan request.files.get() dan request.form.get() di Flask
      FormData formData = FormData.fromMap({
        'room_type': jenisRuangan, 
        'style': style,
        'panjang': panjang,
        'lebar': lebar,
        'tinggi': tinggi,
        'image': await MultipartFile.fromFile(
          image.path,
          // Gunakan ekstensi yang jelas agar Image.open(file) di Flask tidak error
          filename: 'upload_image.jpg', 
        ),
      });

      final response = await _dio.post(
        '$_baseUrl/generate', // Hasilnya: .../api/generate
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            // PENTING: JANGAN tambahkan 'Content-Type': 'multipart/form-data' di sini.
            // Biarkan Dio yang membuat header otomatis beserta boundary-nya.
          },
          // Tambahkan validasi status agar kita bisa melihat error body meskipun status 400
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 400) {
        print("Backend 400 Error: ${response.data}");
        throw Exception("Server menolak request: ${response.data['message']}");
      }

      return response.data;
    } on DioException catch (e) {
      print("Dio Error: ${e.message}");
      print("Response Data: ${e.response?.data}");
      rethrow;
    }
  }
}
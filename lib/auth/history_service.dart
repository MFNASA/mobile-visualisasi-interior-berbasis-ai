import 'dart:io';
import 'package:dio/dio.dart';

class HistoryService {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://yarely-semidefensive-jordan.ngrok-free.dev/api';

  /// Mengambil daftar riwayat dari backend
  Future<List<dynamic>> getHistories(String token) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/history',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data['data'];
    } catch (e) {
      rethrow;
    }
  }

  /// Mendownload gambar dan menyimpannya ke folder Pictures
  Future<String> downloadImage(String url) async {
    try {
      final response = await _dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      // Tentukan lokasi penyimpanan
      final directory = Directory('/storage/emulated/0/Pictures/Visualisasi Interior');

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final filePath = '${directory.path}/design_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(filePath);
      await file.writeAsBytes(response.data);

      return filePath;
    } catch (e) {
      rethrow;
    }
  }
}
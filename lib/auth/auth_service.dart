import 'package:dio/dio.dart';

class AuthService {
  // Inisialisasi Dio
  final Dio _dio = Dio();

  // Base URL dipusatkan di sini
  final String _baseUrl = "https://yarely-semidefensive-jordan.ngrok-free.dev/api";

  /// Fungsi untuk Registrasi Akun Baru
  /// Mengirimkan data [name], [email], dan [password] ke backend.
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        "$_baseUrl/register",
        data: {
          "name": name,
          "email": email,
          "password": password,
        },
      );
      // Mengembalikan response data (biasanya berisi status dan message)
      return response.data;
    } on DioException catch (e) {
      // Mengambil pesan error dari backend jika ada, jika tidak gunakan pesan default
      String errorMsg = e.response?.data['message'] ?? "Terjadi kesalahan saat registrasi";
      throw errorMsg;
    } catch (e) {
      throw "Terjadi kesalahan sistem";
    }
  }

  /// Fungsi untuk Login Manual (Email & Password)
  /// Mengembalikan [String] berupa token jika berhasil.
  Future<String> login(String email, String password) async {
    try {
      final response = await _dio.post(
        "$_baseUrl/login",
        data: {
          "email": email,
          "password": password,
        },
      );
      // Mengembalikan token dari response
      return response.data['token'];
    } on DioException catch (e) {
      String errorMsg = e.response?.data['message'] ?? "Email atau password salah";
      throw errorMsg;
    } catch (e) {
      rethrow;
    }
  }

  /// Fungsi untuk Login Google (Backend API)
  /// Mengembalikan [String] berupa token jika berhasil.
  Future<String> loginGoogle(String email, String? name, String googleId) async {
    try {
      final response = await _dio.post(
        "$_baseUrl/login-google",
        data: {
          "email": email,
          "name": name,
          "google_id": googleId,
        },
      );
      return response.data['token'];
    } on DioException catch (e) {
      String errorMsg = e.response?.data['message'] ?? "Gagal login dengan Google";
      throw errorMsg;
    } catch (e) {
      rethrow;
    }
  }
}
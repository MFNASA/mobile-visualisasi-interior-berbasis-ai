import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../auth/result_service.dart';

class ResultPage extends StatefulWidget {
  final dynamic result;

  const ResultPage({super.key, required this.result});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  int rating = 0;
  bool isLoading = false;

  final TextEditingController feedbackC = TextEditingController();
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  @override
  Widget build(BuildContext context) {
    const String baseUrl =
        "https://yarely-semidefensive-jordan.ngrok-free.dev";

    final String rawImage = widget.result['image_url'] ?? '';
    final String imageUrl = rawImage.startsWith("http")
        ? rawImage
        : baseUrl + rawImage;

    final String message = widget.result['message'] ?? '-';
    final String status = widget.result['status'] ?? '-';

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Desain')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ===== GAMBAR =====
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (c, child, progress) {
                  if (progress == null) return child;
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (_, __, ___) {
                  return const Text("❌ Gagal memuat gambar");
                },
              ),
            ),

            const SizedBox(height: 20),

            _info("Status", status),
            _info("Pesan", message),

            const Divider(height: 30),

            // ===== RATING =====
            const Text(
              "Beri Rating Gambar",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Row(
              children: List.generate(5, (i) {
                return IconButton(
                  onPressed: () {
                    setState(() => rating = i + 1);
                  },
                  icon: Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                );
              }),
            ),

            const SizedBox(height: 10),

            // ===== FEEDBACK =====
            const Text(
              "Saran / Masukan",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: feedbackC,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Tulis saran kamu disini...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== SUBMIT =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: const Text("Kirim Feedback"),
                onPressed: isLoading ? null : submitFeedback,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitFeedback() async {
    if (rating == 0) {
      snack("⭐ Pilih rating dulu ya");
      return;
    }

    if (feedbackC.text.isEmpty) {
      snack("✍️ Saran tidak boleh kosong");
      return;
    }

    setState(() => isLoading = true);

    // AMBIL TOKEN LOGIN
    final token = await storage.read(key: 'jwt_token');

    if (token == null) {
      snack("⚠️ Token tidak ditemukan, login ulang");
      return;
    }

    final success = await ResultService.sendFeedback(
      token: token,
      content: feedbackC.text,
      starRating: rating,
    );

    setState(() => isLoading = false);

    if (success) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Terima kasih 🙏"),
          content: const Text("Feedback berhasil dikirim"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } else {
      snack("❌ Gagal mengirim feedback");
    }
  }

  void snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Widget _info(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'result_page.dart';
import 'history_page.dart';
import '../profile/account_page.dart';
import '../auth/design_service.dart';
import 'chatbot_page.dart'; // PENTING

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? image;
  final ImagePicker picker = ImagePicker();
  final panjangC = TextEditingController();
  final lebarC = TextEditingController();
  final tinggiC = TextEditingController();

  String jenisRuangan = 'Kamar Tidur';
  String styleRuangan = 'Modern';
  bool isLoading = false;

  final FlutterSecureStorage storage = const FlutterSecureStorage();
  final DesignService _designService = DesignService();

  final Color primaryColor = const Color(0xFF6A5AE0);

  Future<void> pickImage(ImageSource source) async {
    if (kIsWeb && source == ImageSource.camera) {
      _showSnackBar('Kamera tidak tersedia di Web', Colors.red);
      return;
    }
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() => image = File(picked.path));
    }
  }

  Future<void> generateDesign() async {
    if (image == null ||
        panjangC.text.isEmpty ||
        lebarC.text.isEmpty ||
        tinggiC.text.isEmpty) {
      _showSnackBar('Lengkapi semua data & foto', Colors.orange);
      return;
    }

    setState(() => isLoading = true);
    try {
      final token = await storage.read(key: 'jwt_token');
      if (token == null) throw Exception("Sesi berakhir");

      final resultData = await _designService.generateInterior(
        token: token,
        image: image!,
        panjang: panjangC.text,
        lebar: lebarC.text,
        tinggi: tinggiC.text,
        jenisRuangan: jenisRuangan,
        style: styleRuangan,
      );

      setState(() => isLoading = false);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(result: resultData),
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('Gagal generate: $e', Colors.red);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text('Staging AI',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text("Halo, Mari Desain!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text("Unggah foto ruangan kosong Anda",
                style: TextStyle(color: Colors.grey)),

            const SizedBox(height: 20),

            // IMAGE PICKER
            GestureDetector(
              onTap: _showPickerOptions,
              child: Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(18),
                  border: image == null
                      ? Border.all(
                          color: primaryColor.withOpacity(0.3), width: 2)
                      : null,
                ),
                child: image == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              size: 50, color: primaryColor),
                          const SizedBox(height: 10),
                          Text("Ketuk untuk tambah foto",
                              style: TextStyle(color: primaryColor)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(image!, fit: BoxFit.cover),
                      ),
              ),
            ),

            const SizedBox(height: 25),

            const Text("Detail Ruangan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                    child: _buildInputField(
                        panjangC, 'Panjang', Icons.straighten)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildInputField(
                        lebarC, 'Lebar', Icons.square_foot)),
                const SizedBox(width: 12),
                Expanded(
                    child:
                        _buildInputField(tinggiC, 'Tinggi', Icons.height)),
              ],
            ),

            const SizedBox(height: 15),

            _buildDropdownField(
              'Jenis Ruangan',
              jenisRuangan,
              ['Kamar Tidur', 'Ruang Tamu', 'Dapur'],
              (v) => setState(() => jenisRuangan = v!),
            ),

            const SizedBox(height: 15),

            _buildDropdownField(
              'Gaya Interior',
              styleRuangan,
              ['Modern', 'Minimalis', 'Klasik'],
              (v) => setState(() => styleRuangan = v!),
            ),

            const SizedBox(height: 40),

            // BUTTON PROSES
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: isLoading ? null : generateDesign,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('PROSES DESAIN AI',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
              ),
            ),

            const SizedBox(height: 15),

            // BUTTON CHATBOT
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChatbotPage(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primaryColor, width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline,
                        color: primaryColor),
                    const SizedBox(width: 10),
                    Text(
                      'CHATBOT AI',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.photo, color: primaryColor),
            title: const Text("Pilih dari Galeri"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: primaryColor),
            title: const Text("Ambil Foto"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(
      TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdownField(String label, String value,
      List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          labelStyle: TextStyle(color: primaryColor),
        ),
        items: items
            .map((e) =>
                DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

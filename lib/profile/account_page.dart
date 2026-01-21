import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../auth/profile_service.dart';
import '../auth/login_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final ProfileService _profileService = ProfileService();
  final _storage = const FlutterSecureStorage();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isLoading = true;
  bool _isUpdating = false;

  final Color primaryColor = const Color(0xFF6A5AE0);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) return;

      final response = await _profileService.getProfile(token);

      Map<String, dynamic> userData;
      if (response.containsKey('data')) {
        userData = response['data'];
      } else {
        userData = response;
      }

      setState(() {
        _nameController.text = userData['name'] ?? '';
        _emailController.text = userData['email'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar("Gagal memuat profil", Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          'Pengaturan Akun',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
          )
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 40),

                  _buildTextField(
                    _nameController,
                    'Nama Lengkap',
                    Icons.person_outline,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    _emailController,
                    'Email',
                    Icons.email_outlined,
                  ),
                  const SizedBox(height: 16),

                  _buildPasswordField(),
                  const SizedBox(height: 40),

                  _buildSaveButton(),
                  const SizedBox(height: 16),

                  _buildLogoutButton(),
                ],
              ),
            ),
    );
  }

  // ================= WIDGETS =================

  Widget _buildAvatar() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: 60,
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(Icons.person_rounded, size: 70, color: primaryColor),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _newPasswordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password Baru',
        prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isUpdating ? null : _handleUpdate,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isUpdating
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'SIMPAN PERUBAHAN',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout_rounded, color: Colors.red),
        label: const Text(
          "LOGOUT",
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.red, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ================= LOGIC =================

  Future<void> _handleUpdate() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty) {
      _showSnackBar("Nama dan Email tidak boleh kosong", Colors.orange);
      return;
    }

    setState(() => _isUpdating = true);

    try {
      final token = await _storage.read(key: 'jwt_token');

      await _profileService.updateProfile(
        token!,
        _nameController.text,
        _emailController.text,
        newPassword: _newPasswordController.text,
      );

      _newPasswordController.clear();

      _showSnackBar("Profil berhasil diperbarui", Colors.green);
    } catch (e) {
      _showSnackBar("Gagal memperbarui profil", Colors.red);
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _handleLogout() async {
    await _storage.delete(key: 'jwt_token');
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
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
}

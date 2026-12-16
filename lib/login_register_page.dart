
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Alamat backend XAMPP untuk Android Emulator
const String baseUrl = 'http://localhost/laundry_api';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {
  bool isLogin = true;
  bool isLoading = false;
  String? errorMessage;

  bool _showLoginPassword = false;
  bool _showRegPassword = false;
  bool _showConfirmPassword = false;

  final TextEditingController _loginEmailController =
      TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();

  final TextEditingController _regNamaController =
      TextEditingController();
  final TextEditingController _regEmailController =
      TextEditingController();
  final TextEditingController _regPasswordController =
      TextEditingController();
  final TextEditingController _regConfirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNamaController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _prosesForm() async {
     debugPrint('TOMBOL LOGIN DITEKAN');
    setState(() {
      errorMessage = null;
    });

    if (isLogin) {
      if (_loginEmailController.text.trim().isEmpty ||
          _loginPasswordController.text.isEmpty) {
        setState(() {
          errorMessage = 'Email dan password wajib diisi!';
        });
        return;
      }
    } else {
      if (_regNamaController.text.trim().isEmpty ||
          _regEmailController.text.trim().isEmpty ||
          _regPasswordController.text.isEmpty ||
          _regConfirmPasswordController.text.isEmpty) {
        setState(() {
          errorMessage = 'Semua kolom wajib diisi!';
        });
        return;
      }

      if (_regPasswordController.text.length < 8) {
        setState(() {
          errorMessage = 'Password minimal 8 karakter!';
        });
        return;
      }

      if (_regPasswordController.text !=
          _regConfirmPasswordController.text) {
        setState(() {
          errorMessage = 'Password tidak cocok!';
        });
        return;
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      final String endpoint =
          isLogin ? '$baseUrl/login.php' : '$baseUrl/register.php';

      final Map<String, dynamic> data = isLogin
          ? {
              'email': _loginEmailController.text.trim(),
              'password': _loginPasswordController.text,
            }
          : {
              'nama': _regNamaController.text.trim(),
              'email': _regEmailController.text.trim(),
              'password': _regPasswordController.text,
            };

      final response = await http
    .post(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(data),
    )
    .timeout(const Duration(seconds: 15));

debugPrint('STATUS: ${response.statusCode}');
debugPrint('RESPONS SERVER: ${response.body}');

      final hasil = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && hasil['success'] == true) {
        if (isLogin) {
          final user = hasil['user'];
          final String role = user['role'] ?? 'customer';

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Berhasil masuk!'),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => role == 'admin'
                  ? AdminDashboard(nama: user['nama'])
                  : CustomerDashboard(nama: user['nama']),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pendaftaran berhasil! Silakan masuk.'),
              backgroundColor: Colors.green,
            ),
          );

          setState(() {
            isLogin = true;
            _loginEmailController.text =
                _regEmailController.text.trim();

            _regNamaController.clear();
            _regEmailController.clear();
            _regPasswordController.clear();
            _regConfirmPasswordController.clear();

            _showRegPassword = false;
            _showConfirmPassword = false;
          });
        }
      } else {
        setState(() {
          errorMessage = hasil['message'] ?? 'Terjadi kesalahan.';
        });
      }
    } catch (e) {
  debugPrint('ERROR LOGIN/REGISTER: $e');

  if (!mounted) return;

  setState(() {
    errorMessage = 'Terjadi kesalahan: $e';
  });
} finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isLogin)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.blue,
                          ),
                          onPressed: () {
                            setState(() {
                              isLogin = true;
                              errorMessage = null;
                            });
                          },
                        ),
                      ),

                    Icon(
                      isLogin
                          ? Icons.local_laundry_service
                          : Icons.person_add,
                      size: 64,
                      color: Colors.blue,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      isLogin
                          ? 'Selamat Datang di WZ Laundry!'
                          : 'Daftar Akun Baru',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isLogin
                          ? 'Masuk untuk memesan layanan laundry'
                          : 'Lengkapi data diri untuk membuat akun',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),

                    const SizedBox(height: 24),

                    if (errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.red[200]!,
                          ),
                        ),
                        child: Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (isLogin) ...[
                      TextField(
                        controller: _loginEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _loginPasswordController,
                        obscureText: !_showLoginPassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showLoginPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _showLoginPassword =
                                    !_showLoginPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _regNamaController,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.badge),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _regEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _regPasswordController,
                        obscureText: !_showRegPassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showRegPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _showRegPassword = !_showRegPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _regConfirmPasswordController,
                        obscureText: !_showConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showConfirmPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _showConfirmPassword =
                                    !_showConfirmPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: isLoading ? null : _prosesForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              isLogin ? 'Masuk' : 'Daftar Sekarang',
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),

                    const SizedBox(height: 16),

                    if (isLogin)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            isLogin = false;
                            errorMessage = null;
                          });
                        },
                        child: const Text(
                          'Belum punya akun? Daftar di sini',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Dashboard sementara untuk pelanggan
class CustomerDashboard extends StatelessWidget {
  final String nama;

  const CustomerDashboard({super.key, required this.nama});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LaundryKu - Pelanggan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_laundry_service,
              size: 70,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              'Selamat datang, $nama!',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Dashboard Pelanggan LaundryKu'),
          ],
        ),
      ),
    );
  }
}

// Dashboard sementara untuk admin
class AdminDashboard extends StatelessWidget {
  final String nama;

  const AdminDashboard({super.key, required this.nama});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LaundryKu - Admin'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 70,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              'Selamat datang, $nama!',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Dashboard Admin LaundryKu'),
          ],
        ),
      ),
    );
  }
}

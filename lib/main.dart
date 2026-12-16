
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://localhost/laundry_api';

void main() {
  runApp(const LaundryKuApp());
}

class LaundryKuApp extends StatelessWidget {
  const LaundryKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LaundryKu',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Arial',
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Email dan password wajib diisi');
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text.trim(),
          'password': passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (data['success'] == true) {
        final user = data['user'];

        if (user['role'] == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminDashboard(
                nama: user['nama'],
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => CustomerDashboard(
  nama: user['nama'],
  userId: int.parse(user['id'].toString()),
),
            ),
          );
        }
      } else {
        showMessage(data['message']);
      }
    } catch (e) {
      showMessage('Tidak dapat terhubung ke server');
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.local_laundry_service,
                size: 90,
                color: Colors.blue,
              ),
              const Text(
                'LaundryKu',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const Text('Bersih, Rapi, Praktis!'),
              const SizedBox(height: 35),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : login,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text('LOGIN'),
                ),
              ),

              const SizedBox(height: 15),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterPage(),
                    ),
                  );
                },
                child: const Text('Belum punya akun? Daftar di sini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nama = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> register() async {
    if (nama.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': nama.text.trim(),
          'email': email.text.trim(),
          'password': password.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'])),
      );

      if (data['success'] == true) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server tidak terhubung')),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    nama.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(
              Icons.local_laundry_service,
              size: 80,
              color: Colors.blue,
            ),
            const Text(
              'Daftar LaundryKu',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (minimal 8 karakter)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : register,
                child: loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('DAFTAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class CustomerDashboard extends StatefulWidget {
  final String nama;
  final int userId;

  const CustomerDashboard({
    super.key,
    required this.nama,
    required this.userId,
  });
  @override
  State<CustomerDashboard> createState() =>
      _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int selectedIndex = 0;
bool loadingPesanan = true;
String? errorPesanan;
List<Map<String, dynamic>> daftarPesanan = [];
int jumlahNotifikasi = 0;
@override
void initState() {
  super.initState();
  ambilPesanan();
  ambilNotifikasi();
}

Future<void> ambilPesanan() async {
  if (mounted) {
    setState(() {
      loadingPesanan = true;
      errorPesanan = null;
    });
  }

  try {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/pesanan_saya.php?user_id=${widget.userId}',
      ),
    );

    final hasil = jsonDecode(response.body);

    if (response.statusCode == 200 && hasil['success'] == true) {
      final List data = hasil['data'];

      if (!mounted) return;

      setState(() {
        daftarPesanan = data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        loadingPesanan = false;
      });
    } else {
      throw Exception(
        hasil['message'] ?? 'Gagal mengambil pesanan',
      );
    }
  } catch (e) {
    if (!mounted) return;

    setState(() {
      errorPesanan = 'Gagal memuat pesanan. Periksa koneksi server.';
      loadingPesanan = false;
    });

    print('ERROR PESANAN SAYA: $e');
  }
}
Future<void> ambilNotifikasi() async {
  try {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/notifikasi.php?user_id=${widget.userId}',
      ),
    );

    final hasil = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        hasil['success'] == true &&
        mounted) {
      setState(() {
        jumlahNotifikasi =
            int.tryParse(hasil['jumlah'].toString()) ?? 0;
      });
    }
  } catch (e) {
    print('ERROR NOTIFIKASI: $e');
  }
}
Future<void> bacaNotifikasi() async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/baca_notifikasi.php'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'user_id': widget.userId,
      }),
    );

    final hasil = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        hasil['success'] == true &&
        mounted) {
      setState(() {
        jumlahNotifikasi = 0;
      });
    }
  } catch (e) {
    print('ERROR BACA NOTIFIKASI: $e');
  }
}
String formatHarga(dynamic harga) {
  final angka = double.tryParse(harga.toString()) ?? 0;
  return 'Rp${angka.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  )}';
}
  final Color primaryBlue = const Color(0xFF1976D2);
  final Color lightBlue = const Color(0xFFEAF4FF);

  
Widget buildServiceCard(
  String title,
  String description,
  IconData icon,
) {
  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () {
      print('LAYANAN DIKLIK: $title');
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderFormPage(
  layanan: title,
  userId: widget.userId,
),
        ),
      );
    },
    child: Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 30,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}


  Widget buildHomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: lightBlue,
                child: Icon(
                  Icons.person,
                  color: primaryBlue,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang,',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      widget.nama,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Belum ada notifikasi baru'),
                    ),
                  );
                },
                icon: Icon(
                  Icons.notifications_none,
                  color: primaryBlue,
                  size: 28,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // BANNER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1976D2),
                  Color(0xFF42A5F5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WZ LAUNDRY!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pakaian bersih, harum, dan rapi.\nSerahkan urusan cucian kepada kami!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Laundry jadi lebih praktis!',
                    style: TextStyle(
                      color: Color(0xFF1976D2),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // LAYANAN
          const Text(
            'Layanan Kami',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Pilih layanan sesuai kebutuhanmu',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                buildServiceCard(
                  'Cuci Kering',
                  'Pakaian bersih dan kering',
                  Icons.local_laundry_service,
                ),
                const SizedBox(width: 13),
                buildServiceCard(
                  'Cuci Setrika',
                  'Bersih, rapi, dan wangi',
                  Icons.iron,
                ),
                const SizedBox(width: 13),
                buildServiceCard(
                  'Setrika Saja',
                  'Pakaian lebih rapi',
                  Icons.checkroom,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // KEUNGGULAN
          const Text(
            'Mengapa Memilih Kami?',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          buildFeature(
            Icons.verified,
            'Hasil Berkualitas',
            'Pakaian dicuci dengan teliti.',
          ),
          buildFeature(
            Icons.access_time,
            'Proses Praktis',
            'Layanan laundry lebih mudah.',
          ),
          buildFeature(
            Icons.clean_hands,
            'Bersih dan Wangi',
            'Pakaian siap digunakan kembali.',
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget buildFeature(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryBlue),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
Widget buildOrdersPage() {
  if (loadingPesanan) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  if (errorPesanan != null) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              errorPesanan!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: ambilPesanan,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  if (daftarPesanan.isEmpty) {
    return RefreshIndicator(
      onRefresh: ambilPesanan,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 450,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 85,
                      color: Colors.blue[300],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Belum Ada Pesanan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pesanan laundry yang kamu buat '
                      'akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  return RefreshIndicator(
    onRefresh: ambilPesanan,
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Pesanan Saya',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Riwayat pesanan laundry kamu',
          style: TextStyle(color: Colors.grey[600]),
        ),
        const SizedBox(height: 18),

        ...daftarPesanan.map((pesanan) {
          final status = pesanan['status']?.toString() ?? 'Menunggu';

          Color warnaStatus = Colors.orange;
          if (status == 'Diproses') {
            warnaStatus = Colors.blue;
          } else if (status == 'Selesai') {
            warnaStatus = Colors.green;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_laundry_service,
                      color: Color(0xFF1976D2),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        pesanan['jenis_layanan']?.toString() ?? '-',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: warnaStatus.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: warnaStatus,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 25),
                _barisDetailPesanan(
                  'Jenis pengerjaan',
                  pesanan['jenis_pengerjaan']?.toString() ?? '-',
                ),
                _barisDetailPesanan(
                  'Berat cucian',
                  '${pesanan['berat']} kg',
                ),
                _barisDetailPesanan(
                  'Tanggal pesanan',
                  pesanan['tanggal_pesan']?.toString() ?? '-',
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total harga',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      formatHarga(pesanan['total_harga']),
                      style: const TextStyle(
                        color: Color(0xFF1976D2),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

Widget _barisDetailPesanan(String judul, String nilai) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          judul,
          style: TextStyle(color: Colors.grey[600]),
        ),
        Text(
          nilai,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}


  Widget buildProfilePage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: lightBlue,
              child: Icon(
                Icons.person,
                size: 55,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.nama,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text('Pelanggan WZ Laundry'),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      buildOrdersPage(),
      buildProfilePage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'WZ Laundry!',
          style: TextStyle(
            color: Color(0xFF1976D2),
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        
onTap: (index) {
  setState(() {
    selectedIndex = index;
  });

  if (index == 1) {
    ambilPesanan();
    bacaNotifikasi();
  }
},

        selectedItemColor: primaryBlue,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
  icon: Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.receipt_long_outlined),
      if (jumlahNotifikasi > 0)
        Positioned(
          right: -8,
          top: -6,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 18,
              minHeight: 18,
            ),
            child: Text(
              jumlahNotifikasi > 9
                  ? '9+'
                  : '$jumlahNotifikasi',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  ),
  activeIcon: Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.receipt_long),
      if (jumlahNotifikasi > 0)
        Positioned(
          right: -8,
          top: -6,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 18,
              minHeight: 18,
            ),
            child: Text(
              jumlahNotifikasi > 9
                  ? '9+'
                  : '$jumlahNotifikasi',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  ),
  label: 'Pesanan',
),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}



class AdminDashboard extends StatefulWidget {
  final String nama;

  const AdminDashboard({
    super.key,
    required this.nama,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final Color primaryBlue = const Color(0xFF1976D2);

  bool loading = true;
  String errorMessage = '';
  List<dynamic> daftarPesanan = [];

  @override
  void initState() {
    super.initState();
    ambilPesanan();
  }

  Future<void> ambilPesanan() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = '';
      });
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/daftar_pesanan.php'),
      );

      final hasil = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 &&
          hasil['success'] == true) {
        setState(() {
          daftarPesanan = hasil['data'] ?? [];
          loading = false;
        });
      } else {
        setState(() {
          errorMessage =
              hasil['message'] ?? 'Gagal mengambil pesanan';
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server';
        loading = false;
      });
    }
  }

  int get jumlahPesanan => daftarPesanan.length;

  int get jumlahPelanggan {
    return daftarPesanan
        .map((p) => p['nama_pelanggan'])
        .toSet()
        .length;
  }

  int get jumlahSelesai {
    return daftarPesanan
        .where((p) => p['status'] == 'Selesai')
        .length;
  }

  double get totalPendapatan {
    return daftarPesanan.fold(0.0, (total, p) {
      if (p['status'] == 'Selesai') {
        return total +
            (double.tryParse(
                  p['total_harga'].toString(),
                ) ??
                0);
      }
      return total;
    });
  }

  String rupiah(dynamic angka) {
    final nilai =
        (double.tryParse(angka.toString()) ?? 0).toStringAsFixed(0);

    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$hasil';
  }

  void bukaHalaman(String judul, Widget halaman) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => halaman,
      ),
    );
  }

  Widget menuAdmin(
    String judul,
    String keterangan,
    IconData icon,
    VoidCallback aksi,
  ) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 35, color: primaryBlue),
            const SizedBox(height: 15),
            Text(
              judul,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              keterangan,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget ringkasan(String judul, String nilai, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryBlue, size: 27),
          const SizedBox(height: 10),
          Text(
            nilai,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            judul,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }


Future<void> ubahStatus(dynamic pesanan, String statusBaru) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/ubah_status.php'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'id': pesanan['id'],
        'status': statusBaru,
      }),
    );

    final hasil = jsonDecode(response.body);

    if (hasil['success'] == true) {
      await ambilPesanan();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status berhasil diubah menjadi $statusBaru'),
        ),
      );
    } else {
      throw Exception(hasil['message'] ?? 'Gagal mengubah status');
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal mengubah status: $e'),
      ),
    );
  }
}

  Widget kartuPesanan(dynamic pesanan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pesanan['nama_pelanggan']?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text('Layanan: ${pesanan['jenis_layanan']}'),
          Text('Pengerjaan: ${pesanan['jenis_pengerjaan']}'),
          Text('Berat: ${pesanan['berat']} kg'),
          Text('Tanggal: ${pesanan['tanggal_pesan']}'),
          const SizedBox(height: 5),
          Text(
            'Total: ${rupiah(pesanan['total_harga'])}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 5),
          
const SizedBox(height: 12),

Row(
  children: [
    const Text(
      'Status:',
      style: TextStyle(
        fontWeight: FontWeight.bold,
      ),
    ),
    const SizedBox(width: 12),
    DropdownButton<String>(
      value: [
        'Menunggu',
        'Diproses',
        'Selesai',
      ].contains(pesanan['status'])
          ? pesanan['status'].toString()
          : 'Menunggu',
      items: const [
        DropdownMenuItem(
          value: 'Menunggu',
          child: Text('Menunggu'),
        ),
        DropdownMenuItem(
          value: 'Diproses',
          child: Text('Diproses'),
        ),
        DropdownMenuItem(
          value: 'Selesai',
          child: Text('Selesai'),
        ),
      ],
      onChanged: (statusBaru) {
        if (statusBaru != null) {
          ubahStatus(pesanan, statusBaru);
        }
      },
    ),
  ],
),

        ],
      ),
    );
  }

  Widget halamanPesanan() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Daftar Pesanan'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: ambilPesanan,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : daftarPesanan.isEmpty
                  ? const Center(
                      child: Text('Belum ada pesanan pelanggan.'),
                    )
                  : RefreshIndicator(
                      onRefresh: ambilPesanan,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: daftarPesanan.length,
                        itemBuilder: (context, index) {
                          return kartuPesanan(
                            daftarPesanan[index],
                          );
                        },
                      ),
                    ),
    );
  }

  Widget halamanPelanggan() {
    final pelanggan = <String>{};

    for (final p in daftarPesanan) {
      pelanggan.add(
        p['nama_pelanggan']?.toString() ?? '-',
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: pelanggan.map((nama) {
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(nama),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget halamanLayanan() {
    final layanan = [
      {
        'nama': 'Cuci Kering',
        'reguler': 5000,
        'express': 10000,
      },
      {
        'nama': 'Cuci Setrika',
        'reguler': 7000,
        'express': 12000,
      },
      {
        'nama': 'Setrika Saja',
        'reguler': 4000,
        'express': 9000,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Daftar Layanan'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: layanan.map((item) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama'].toString(),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Reguler: ${rupiah(item['reguler'])}/kg',
                  ),
                  Text(
                    'Express: ${rupiah(item['express'])}/kg',
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget halamanLaporan() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Laporan Transaksi'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ringkasan(
                  'Total Pesanan',
                  jumlahPesanan.toString(),
                  Icons.receipt_long,
                ),
                const SizedBox(height: 12),
                ringkasan(
                  'Pesanan Selesai',
                  jumlahSelesai.toString(),
                  Icons.check_circle,
                ),
                const SizedBox(height: 12),
                ringkasan(
                  'Total Pendapatan',
                  rupiah(totalPendapatan),
                  Icons.account_balance_wallet,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Pendapatan dihitung dari pesanan dengan status Selesai.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'WZ Laundry - Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: ambilPesanan,
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: ambilPesanan,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat Datang, ${widget.nama}!',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text('Kelola layanan laundry dengan mudah.'),

              const SizedBox(height: 25),

              const Text(
                'Ringkasan Dashboard',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              if (loading)
                const Center(
                  child: CircularProgressIndicator(),
                )
              else if (errorMessage.isNotEmpty)
                Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red),
                )
              else
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ringkasan(
                            'Pesanan',
                            jumlahPesanan.toString(),
                            Icons.receipt_long,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ringkasan(
                            'Pelanggan',
                            jumlahPelanggan.toString(),
                            Icons.people,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ringkasan(
                            'Selesai',
                            jumlahSelesai.toString(),
                            Icons.check_circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ringkasan(
                            'Pendapatan',
                            rupiah(totalPendapatan),
                            Icons.account_balance_wallet,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

              const SizedBox(height: 30),

              const Text(
                'Menu Admin',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  menuAdmin(
                    'Pesanan',
                    'Lihat pesanan pelanggan',
                    Icons.receipt_long,
                    () => bukaHalaman(
                      'Pesanan',
                      halamanPesanan(),
                    ),
                  ),
                  menuAdmin(
                    'Pelanggan',
                    'Lihat data pelanggan',
                    Icons.people,
                    () => bukaHalaman(
                      'Pelanggan',
                      halamanPelanggan(),
                    ),
                  ),
                  menuAdmin(
                    'Layanan',
                    'Jenis dan harga laundry',
                    Icons.local_laundry_service,
                    () => bukaHalaman(
                      'Layanan',
                      halamanLayanan(),
                    ),
                  ),
                  menuAdmin(
                    'Laporan Transaksi',
                    'Ringkasan transaksi',
                    Icons.bar_chart,
                    () => bukaHalaman(
                      'Laporan',
                      halamanLaporan(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.all(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




class OrderFormPage extends StatefulWidget {
  final String layanan;
  final int userId;

  const OrderFormPage({
    super.key,
    required this.layanan,
    required this.userId,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final TextEditingController beratController =
      TextEditingController();

  DateTime tanggalPesan = DateTime.now();
  bool isLoading = false;

  String jenisPengerjaan = 'Reguler';

  // Harga dasar setiap layanan
  int get hargaDasarPerKg {
    if (widget.layanan == 'Cuci Kering') {
      return 5000;
    } else if (widget.layanan == 'Cuci Setrika') {
      return 7000;
    } else {
      return 4000;
    }
  }

  // Harga Express ditambah Rp5.000/kg
  int get hargaPerKg {
    if (jenisPengerjaan == 'Express') {
      return hargaDasarPerKg + 5000;
    }
    return hargaDasarPerKg;
  }

  double get perkiraanTotal {
    final berat = double.tryParse(
      beratController.text.replaceAll(',', '.'),
    ) ?? 0;

    return berat * hargaPerKg;
  }

  String formatRupiah(num angka) {
    final nilai = angka.toStringAsFixed(0);
    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$hasil';
  }

  @override
  void dispose() {
    beratController.dispose();
    super.dispose();
  }

  Future<void> simpanPesanan() async {
    final berat = double.tryParse(
      beratController.text.replaceAll(',', '.'),
    );

    if (berat == null || berat <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan berat pakaian dengan benar'),
        ),
      );
      return;
    }

    final tanggal =
        '${tanggalPesan.year}-'
        '${tanggalPesan.month.toString().padLeft(2, '0')}-'
        '${tanggalPesan.day.toString().padLeft(2, '0')}';

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pesan.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'user_id': widget.userId,
          'jenis_layanan': widget.layanan,
          'jenis_pengerjaan': jenisPengerjaan,
          'berat': berat,
          'tanggal_pesan': tanggal,
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

     
if (data['success'] == true) {
  final pesananId = int.parse(
    data['pesanan_id'].toString(),
  );

  final totalHarga = double.parse(
    data['total_harga'].toString(),
  );

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => PaymentPage(
        pesananId: pesananId,
        totalHarga: totalHarga,
      ),
    ),
  );
}

       else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message'] ?? 'Pesanan gagal disimpan',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat terhubung ke server'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget pilihanPengerjaan(
    String nama,
    String keterangan,
    int harga,
  ) {
    final dipilih = jenisPengerjaan == nama;

    return InkWell(
      onTap: () {
        setState(() {
          jenisPengerjaan = nama;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: dipilih ? const Color(0xFFEAF4FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dipilih ? Colors.blue : Colors.grey.shade300,
            width: dipilih ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              dipilih
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: Colors.blue,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    keterangan,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${formatRupiah(harga)}/kg',
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Form Pemesanan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Pesanan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            const Text('Jenis Layanan'),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.layanan,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Jenis Pengerjaan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            pilihanPengerjaan(
              'Reguler',
              'Pengerjaan dengan waktu normal',
              hargaDasarPerKg,
            ),

            pilihanPengerjaan(
              'Express',
              'Pengerjaan lebih cepat',
              hargaDasarPerKg + 5000,
            ),

            const SizedBox(height: 10),

            const Text('Berat Pakaian (Kg)'),
            const SizedBox(height: 8),

            TextField(
              controller: beratController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Contoh: 3',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Tanggal Pemesanan'),
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final tanggal = await showDatePicker(
                    context: context,
                    initialDate: tanggalPesan,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(
                      const Duration(days: 90),
                    ),
                  );

                  if (tanggal != null) {
                    setState(() {
                      tanggalPesan = tanggal;
                    });
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  '${tanggalPesan.day}/${tanggalPesan.month}/${tanggalPesan.year}',
                ),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Perkiraan Pembayaran',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Harga per kg: ${formatRupiah(hargaPerKg)}'),
                  const SizedBox(height: 5),
                  Text(
                    formatRupiah(perkiraanTotal),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    '*Total akhir mengikuti berat cucian.',
                    style: TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpanPesanan,
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Buat Pesanan',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class PaymentPage extends StatefulWidget {
  final int pesananId;
  final double totalHarga;

  const PaymentPage({
    super.key,
    required this.pesananId,
    required this.totalHarga,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String metodePembayaran = 'QRIS';
  bool isLoading = false;

  String formatRupiah(num angka) {
    final nilai = angka.toStringAsFixed(0);
    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp$hasil';
  }

  Future<void> buatPembayaran() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/buat_pembayaran.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'pesanan_id': widget.pesananId,
          'metode_pembayaran': metodePembayaran,
        }),
      );

      final hasil = jsonDecode(response.body);

      if (!mounted) return;

      if (hasil['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data pembayaran berhasil dibuat'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              hasil['message'] ?? 'Pembayaran gagal dibuat',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat terhubung ke server'),
        ),
      );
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
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Pesanan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nomor Pesanan: ${widget.pesananId}'),
                  const SizedBox(height: 10),
                  const Text('Total Pembayaran'),
                  const SizedBox(height: 5),
                  Text(
                    formatRupiah(widget.totalHarga),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...['QRIS', 'Transfer Bank', 'Tunai'].map((metode) {
              return Card(
                child: RadioListTile<String>(
                  value: metode,
                  groupValue: metodePembayaran,
                  title: Text(metode),
                  onChanged: (value) {
                    setState(() {
                      metodePembayaran = value!;
                    });
                  },
                ),
              );
            }),
            if (metodePembayaran == 'QRIS') ...[
              const SizedBox(height: 15),
              const Center(
                child: Text(
                  'Scan QRIS WZ Laundry',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Image.asset(
                  'assets/images/qris_wz.png',
                  height: 230,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text('Gambar QRIS tidak ditemukan');
                  },
                ),
              ),
            ],
           
if (metodePembayaran == 'Transfer Bank')
  Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bank SeaBank',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text('Nomor Rekening:'),
        const SelectableText(
          '9017 5321 4214',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Atas Nama: Zaskia Rizki'),
        const SizedBox(height: 12),
        const Text(
          'Silakan transfer sesuai total pembayaran '
          'dan tunjukkan bukti transfer kepada kasir.',
        ),
      ],
    ),
  ),

              
            if (metodePembayaran == 'Tunai')
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Silakan lakukan pembayaran langsung kepada kasir.',
                ),
              ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : buatPembayaran,
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Lanjutkan Pembayaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

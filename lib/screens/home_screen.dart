import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import 'login_screen.dart';
import 'form_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel untuk mengatur tab mana yang aktif (0=Beranda, 1=Statistik, 2=Profil)
  int _currentIndex = 0;

  // Variabel Database
  DbHelper dbHelper = DbHelper();
  List<Transaksi> listTransaksi = [];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // Fungsi mengambil data terbaru dari Database SQLite
  _refreshData() async {
    final list = await dbHelper.getTransaksi();
    setState(() => listTransaksi = list);
  }

  // Fungsi Logika Statistik: Menghitung Total Pengeluaran
  double _hitungTotal() {
    double total = 0;
    for (var item in listTransaksi) {
      // Mengubah text string menjadi angka untuk dijumlahkan
      total += double.tryParse(item.jumlah) ?? 0;
    }
    return total;
  }

  // Fungsi Logout Aman (Hapus Sesi)
  _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (c) => const LoginScreen()),
    );
  }

  // =========================================
  // BAGIAN 1: TAMPILAN BERANDA (List Transaksi)
  // =========================================
  Widget _buildBeranda() {
    return Column(
      children: [
        // Header Gradient Biru
        Container(
          padding: const EdgeInsets.only(
            top: 60,
            left: 25,
            right: 25,
            bottom: 30,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.blueAccent],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.account_balance_wallet, color: Colors.white, size: 30),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Selamat Datang,",
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "KasKu Manager",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Daftar List Transaksi
        Expanded(
          child: listTransaksi.isEmpty
              ? const Center(child: Text("Belum ada data transaksi"))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: listTransaksi.length,
                  itemBuilder: (context, index) {
                    final item = listTransaksi[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.indigo,
                          child: Icon(Icons.receipt_long, color: Colors.white),
                        ),
                        title: Text(
                          item.judul,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Rp ${item.jumlah}",
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        // Tombol Aksi di Kanan (Edit & Hapus)
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.orange,
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (c) => FormScreen(transaksi: item),
                                ),
                              ).then((_) => _refreshData()),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await dbHelper.deleteTransaksi(item.id!);
                                _refreshData();
                              },
                            ),
                          ],
                        ),
                        // Klik untuk lihat detail
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => DetailScreen(transaksi: item),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // =========================================
  // BAGIAN 2: TAMPILAN STATISTIK (Total)
  // =========================================
  Widget _buildStatistik() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.pie_chart_rounded,
              size: 100,
              color: Colors.indigo,
            ),
            const SizedBox(height: 20),
            const Text(
              "Total Pengeluaran",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              "Rp ${_hitungTotal().toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Dari total ${listTransaksi.length} transaksi",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================
  // BAGIAN 3: TAMPILAN PROFIL (Akun)
  // =========================================
  Widget _buildProfil() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 60,
            backgroundColor: Colors.indigo,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            "Admin KasKu",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text("admin@kasku.com", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 40),

          // Tombol Logout Merah
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text("Keluar Aplikasi"),
          ),
        ],
      ),
    );
  }

  // =========================================
  // UTAMA: BUILD SCAFFOLD & NAVBAR
  // =========================================
  @override
  Widget build(BuildContext context) {
    // List halaman yang akan ditampilkan sesuai urutan Index
    final List<Widget> pages = [
      _buildBeranda(), // Index 0
      _buildStatistik(), // Index 1
      _buildProfil(), // Index 2
    ];

    return Scaffold(
      // Body akan berubah otomatis saat navbar diklik
      body: pages[_currentIndex],

      // NAVBAR BAWAH (3 MENU)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: "Beranda",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: "Statistik",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: "Profil",
          ),
        ],
      ),

      // Floating Action Button (Tombol Tambah)
      // Hanya muncul jika sedang di tab Beranda (Index 0)
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.indigo,
              onPressed: () {
                // Pindah ke FormScreen untuk tambah data
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const FormScreen()),
                ).then((_) => _refreshData());
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null, // Jika di Statistik/Profil, tombol tambah hilang
    );
  }
}

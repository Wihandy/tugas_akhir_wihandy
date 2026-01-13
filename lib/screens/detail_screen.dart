import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/transaksi.dart';

class DetailScreen extends StatelessWidget {
  final Transaksi transaksi;
  const DetailScreen({super.key, required this.transaksi});

  void _kirimWA() async {
    final pesan =
        "Halo, berikut rincian transaksi saya:\nKeperluan: ${transaksi.judul}\nJumlah: Rp ${transaksi.jumlah}\nTanggal: ${transaksi.tanggal}";
    final url = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(pesan)}");
    if (!await launchUrl(url)) {
      throw Exception('Tidak bisa membuka WhatsApp');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rincian")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Detail Pengeluaran",
              style: TextStyle(color: Colors.grey),
            ),
            Text(
              transaksi.judul,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total"),
                Text(
                  "Rp ${transaksi.jumlah}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Waktu"),
                Text(transaksi.tanggal.split('.')[0]),
              ],
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _kirimWA,
              icon: const Icon(Icons.send_rounded),
              label: const Text("Bagikan ke WhatsApp"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

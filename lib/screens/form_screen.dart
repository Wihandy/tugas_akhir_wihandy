import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';

class FormScreen extends StatefulWidget {
  final Transaksi? transaksi;
  const FormScreen({super.key, this.transaksi});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _judul = TextEditingController();
  final _harga = TextEditingController();
  final DbHelper _dbHelper = DbHelper();

  @override
  void initState() {
    super.initState();
    if (widget.transaksi != null) {
      _judul.text = widget.transaksi!.judul;
      _harga.text = widget.transaksi!.jumlah;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaksi == null ? "Tambah" : "Edit Transaksi"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            TextField(
              controller: _judul,
              decoration: InputDecoration(
                labelText: "Nama Keperluan",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _harga,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Harga / Nominal",
                prefixText: "Rp ",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.indigo,
              ),
              onPressed: () async {
                if (widget.transaksi == null) {
                  await _dbHelper.insertTransaksi(
                    Transaksi(
                      judul: _judul.text,
                      jumlah: _harga.text,
                      tanggal: DateTime.now().toString(),
                    ),
                  );
                } else {
                  await _dbHelper.updateTransaksi(
                    Transaksi(
                      id: widget.transaksi!.id,
                      judul: _judul.text,
                      jumlah: _harga.text,
                      tanggal: widget.transaksi!.tanggal,
                    ),
                  );
                }
                Navigator.pop(context);
              },
              child: const Text(
                "SIMPAN",
                style: TextStyle(color: Color.fromARGB(255, 143, 136, 136)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

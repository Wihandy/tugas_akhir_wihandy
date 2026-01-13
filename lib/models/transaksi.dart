class Transaksi {
  int? id;
  String judul;
  String jumlah;
  String tanggal;

  Transaksi({
    this.id,
    required this.judul,
    required this.jumlah,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'judul': judul, 'jumlah': jumlah, 'tanggal': tanggal};
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      judul: map['judul'],
      jumlah: map['jumlah'],
      tanggal: map['tanggal'],
    );
  }
}

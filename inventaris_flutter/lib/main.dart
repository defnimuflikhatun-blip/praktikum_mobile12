import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String baseBackendUrl =
    'http://localhost/praktikum12_mobile/Materi%20Pendukung-20261207/backend';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Praktikum 12 Mobile',
    home: MenuUtamaPage(),
  ));
}

// ==========================================
// 1. HALAMAN MENU PILIHAN UTAMA
// ==========================================
class MenuUtamaPage extends StatelessWidget {
  const MenuUtamaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu Utama Praktikum 12')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Pilih Modul Data:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 260,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.inventory_2),
                  label: const Text('Data Inventaris'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BarangPage()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 260,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.school),
                  label: const Text('Data Mahasiswa'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MahasiswaPage()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. HALAMAN INVENTARIS BARANG
// ==========================================
class Barang {
  final int id;
  final String kode;
  final String nama;
  final int stok;

  Barang({required this.id, required this.kode, required this.nama, required this.stok});

  factory Barang.fromJson(Map<String, dynamic> json) => Barang(
        id: int.parse(json['id'].toString()),
        kode: json['kode'].toString(),
        nama: json['nama'].toString(),
        stok: int.parse(json['stok'].toString()),
      );
}

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});
  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final String apiUrl = '$baseBackendUrl/barang.php';
  List<Barang> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() => list = data.map((e) => Barang.fromJson(e)).toList());
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> tambahStok(Barang b) async {
    await http.patch(
      Uri.parse('$apiUrl?id=${b.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'stok': b.stok + 1}),
    );
    muatData();
  }

  Future<void> hapusBarang(int id) async {
    await http.delete(Uri.parse('$apiUrl?id=$id'));
    muatData();
  }

  void bukaForm({Barang? item}) {
    final kodeCtrl = TextEditingController(text: item?.kode ?? '');
    final namaCtrl = TextEditingController(text: item?.nama ?? '');
    final stokCtrl = TextEditingController(text: item?.stok.toString() ?? '0');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'Tambah Barang' : 'Edit Barang'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: 'Kode')),
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: stokCtrl, decoration: const InputDecoration(labelText: 'Stok'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final body = jsonEncode({
                'kode': kodeCtrl.text,
                'nama': namaCtrl.text,
                'stok': int.tryParse(stokCtrl.text) ?? 0,
              });
              final headers = {'Content-Type': 'application/json'};
              if (item == null) {
                await http.post(Uri.parse(apiUrl), headers: headers, body: body);
              } else {
                await http.put(Uri.parse('$apiUrl?id=${item.id}'), headers: headers, body: body);
              }
              if (mounted) Navigator.pop(context);
              muatData();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris Laboratorium'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: muatData)],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final b = list[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(b.nama),
                    subtitle: Text('${b.kode} | Stok: ${b.stok}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: () => bukaForm(item: b)),
                        IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => tambahStok(b)),
                        IconButton(icon: const Icon(Icons.delete), onPressed: () => hapusBarang(b.id)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ==========================================
// 3. HALAMAN DATA MAHASISWA + FOTO URL
// ==========================================
class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final String prodi;
  final String fakultas;
  final int angkatan;
  final String fotoUrl;

  Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.fakultas,
    required this.angkatan,
    required this.fotoUrl,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
        id: int.parse(json['id'].toString()),
        nim: json['nim'].toString(),
        nama: json['nama'].toString(),
        prodi: json['prodi'].toString(),
        fakultas: json['fakultas'].toString(),
        angkatan: int.parse(json['angkatan'].toString()),
        fotoUrl: (json['foto_url'] ?? '').toString(),
      );
}

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});
  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final String apiUrl = '$baseBackendUrl/mahasiswa.php';
  List<Mahasiswa> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() => list = data.map((e) => Mahasiswa.fromJson(e)).toList());
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> hapusMahasiswa(int id) async {
    await http.delete(Uri.parse('$apiUrl?id=$id'));
    muatData();
  }

  void bukaForm({Mahasiswa? item}) {
    final nimCtrl = TextEditingController(text: item?.nim ?? '');
    final namaCtrl = TextEditingController(text: item?.nama ?? '');
    final prodiCtrl = TextEditingController(text: item?.prodi ?? '');
    final fakultasCtrl = TextEditingController(text: item?.fakultas ?? '');
    final angkatanCtrl = TextEditingController(text: item?.angkatan.toString() ?? '2024');
    final fotoCtrl = TextEditingController(text: item?.fotoUrl ?? 'https://picsum.photos/200');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'Tambah Mahasiswa' : 'Edit Mahasiswa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nimCtrl, decoration: const InputDecoration(labelText: 'NIM')),
              TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: prodiCtrl, decoration: const InputDecoration(labelText: 'Prodi')),
              TextField(controller: fakultasCtrl, decoration: const InputDecoration(labelText: 'Fakultas')),
              TextField(controller: angkatanCtrl, decoration: const InputDecoration(labelText: 'Angkatan'), keyboardType: TextInputType.number),
              TextField(controller: fotoCtrl, decoration: const InputDecoration(labelText: 'URL Gambar')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final body = jsonEncode({
                'nim': nimCtrl.text,
                'nama': namaCtrl.text,
                'prodi': prodiCtrl.text,
                'fakultas': fakultasCtrl.text,
                'angkatan': int.tryParse(angkatanCtrl.text) ?? 2024,
                'foto_url': fotoCtrl.text,
              });
              final headers = {'Content-Type': 'application/json'};
              if (item == null) {
                await http.post(Uri.parse(apiUrl), headers: headers, body: body);
              } else {
                await http.put(Uri.parse('$apiUrl?id=${item.id}'), headers: headers, body: body);
              }
              if (mounted) Navigator.pop(context);
              muatData();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: muatData)],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final m = list[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.grey.shade300,
                      child: m.fotoUrl.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                m.fotoUrl,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.person),
                              ),
                            )
                          : const Icon(Icons.person),
                    ),
                    title: Text('${m.nama} (${m.nim})', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${m.prodi} - ${m.fakultas}\nAngkatan: ${m.angkatan}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: () => bukaForm(item: m)),
                        IconButton(icon: const Icon(Icons.delete), onPressed: () => hapusMahasiswa(m.id)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
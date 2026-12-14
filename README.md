# LostAndFound App

## Deskripsi Aplikasi
LostAndFound adalah aplikasi Android untuk pelaporan dan pencarian barang hilang maupun barang ditemukan yang dibangun menggunakan ekosistem Flutter (Dart), Material Design 3, state management reaktif dengan StatefulWidget dan setState, serta penyimpanan data lokal persisten menggunakan SQLite.

<img src="./skrinsut.png" width="200">

## Fitur Utama dan Tampilan UI

**1. Beranda Daftar Barang, Pencarian, dan Filter Status**
Menampilkan daftar laporan barang hilang dan ditemukan, kolom pencarian real-time, serta filter status atau kategori.

**2. Tambah dan Edit Laporan Barang**
Menampilkan formulir input pelaporan barang hilang atau ditemukan lengkap dengan validasi input wajib.

**3. Detail Barang dan Pembaruan Status Klaim**
Menampilkan rincian informasi barang, kontak pelapor, tombol konfirmasi status diklaim, serta opsi hapus laporan dengan dialog konfirmasi.

**4. Statistik Ringkasan, Navigasi, dan Mode Tema**
Menampilkan ringkasan jumlah barang hilang, ditemukan, dan selesai diklaim, perpindahan layar melalui Navigator, serta pengaturan tema Light dan Dark Mode.

## Arsitektur Sistem
Pengembangan menggunakan pemisahan lapisan yang terstruktur dengan alur UI (Flutter Material 3) -> State Management (StatefulWidget / setState) -> Repository / Database Helper -> Local Storage (SQLite).

## Potongan Kode Penting dan Penjelasan

**1. Data Model Laporan Barang (lib/models/report_model.dart)**
Model data ItemReport mengoperasikan struktur data laporan barang yang mencakup atribut unik seperti id, judul, kategori, lokasi, tanggal, deskripsi, status laporan, serta data pelapor. Model ini dilengkapi metode serialisasi Map untuk mendukung persistensi database lokal SQLite.

```dart
enum ReportStatus { hilang, ditemukan, selesai }

class ItemReport {
  final String id;
  final String title;
  final String category;
  final String location;
  final DateTime date;
  final String description;
  final ReportStatus status;
  final String reporterName;
  final String reporterNim;
  final String reporterWhatsapp;
  final String? imageUrl;

  const ItemReport({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.status,
    required this.reporterName,
    required this.reporterNim,
    required this.reporterWhatsapp,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'location': location,
      'date': date.toIso8601String(),
      'description': description,
      'status': status.name,
      'reporterName': reporterName,
      'reporterNim': reporterNim,
      'reporterWhatsapp': reporterWhatsapp,
      'imageUrl': imageUrl,
    };
  }

  factory ItemReport.fromMap(Map<String, dynamic> map) {
    return ItemReport(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      location: map['location'] as String,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String,
      status: ReportStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ReportStatus.hilang,
      ),
      reporterName: map['reporterName'] as String,
      reporterNim: map['reporterNim'] as String,
      reporterWhatsapp: map['reporterWhatsapp'] as String,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}
```

**2. Pengelolaan Database Lokal SQLite (lib/database/database_helper.dart)**
Kelas DatabaseHelper mengelola pembentukan tabel SQLite bernama reports dan menyediakan operasi CRUD (Create, Read, Update, Delete) secara asinkron untuk memastikan data tersimpan secara persisten pada perangkat.

```dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/report_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lost_and_found.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reports (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL,
        reporterName TEXT NOT NULL,
        reporterNim TEXT NOT NULL,
        reporterWhatsapp TEXT NOT NULL,
        imageUrl TEXT
      )
    ''');
  }

  Future<int> insertReport(ItemReport report) async {
    final db = await instance.database;
    return await db.insert('reports', report.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ItemReport>> getAllReports() async {
    final db = await instance.database;
    final result = await db.query('reports', orderBy: 'date DESC');
    return result.map((json) => ItemReport.fromMap(json)).toList();
  }

  Future<int> updateReport(ItemReport report) async {
    final db = await instance.database;
    return await db.update('reports', report.toMap(),
        where: 'id = ?', whereArgs: [report.id]);
  }

  Future<int> deleteReport(String id) async {
    final db = await instance.database;
    return await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}
```

**3. State Management dan Validasi Data (lib/pages/add_edit_report_page.dart)**
Implementasi validasi form pelaporan barang dan fungsi penambahan atau pembaruan data secara reaktif melalui callback handler yang memperbarui state tampilan secara real-time.

```dart
void _submitForm() {
  if (!(_formKey.currentState?.validate() ?? false)) return;

  final report = ItemReport(
    id: widget.initialReport?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
    title: _titleCtrl.text.trim(),
    category: _selectedCategory,
    location: _locationCtrl.text.trim(),
    date: _selectedDate,
    description: _descriptionCtrl.text.trim(),
    status: _selectedStatus,
    reporterName: widget.activeUser.name,
    reporterNim: widget.activeUser.nim,
    reporterWhatsapp: widget.activeUser.whatsapp,
    imageUrl: _imagePath,
  );

  widget.onSave(report);
}
```

**4. Komponen UI dan Navigasi Material 3 (lib/pages/dashboard_page.dart)**
Implementasi antarmuka Material Design 3 menggunakan Scaffold, CustomScrollView, SliverList, TextField pencarian, serta navigasi antar layar menggunakan Navigator.

```dart
List<ItemReport> get _filteredReports {
  final q = _searchQuery.trim().toLowerCase();
  return widget.reports.where((item) {
    final matchStatus = _selectedStatus == null || item.status == _selectedStatus;
    final matchQuery = q.isEmpty ||
        item.title.toLowerCase().contains(q) ||
        item.location.toLowerCase().contains(q) ||
        item.category.toLowerCase().contains(q) ||
        item.reporterName.toLowerCase().contains(q);
    return matchStatus && matchQuery;
  }).toList();
}

@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final filtered = _filteredReports;

  return Scaffold(
    appBar: AppBar(
      title: Text('Halo, ${widget.activeUser.name}'),
    ),
    body: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Cari nama barang atau lokasi kampus...',
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        SliverList.separated(
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final report = filtered[index];
            return ItemReportCard(
              report: report,
              onTap: () => widget.onSelectReport(report),
            );
          },
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: widget.onCreateReport,
      icon: const Icon(Icons.add),
      label: const Text('Lapor'),
    ),
  );
}
```

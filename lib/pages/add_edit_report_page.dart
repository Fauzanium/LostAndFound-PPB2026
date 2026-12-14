import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/report_model.dart';
import '../widgets/image_picker_box.dart';

class AddEditReportPage extends StatefulWidget {
  final UserAccount activeUser;
  final ItemReport? initialReport;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<ItemReport> onSave;

  const AddEditReportPage({
    super.key,
    required this.activeUser,
    this.initialReport,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onSave,
  });

  @override
  State<AddEditReportPage> createState() => _AddEditReportPageState();
}

class _AddEditReportPageState extends State<AddEditReportPage> {
  static const List<String> _categories = [
    'Dokumen/KTM',
    'Elektronik',
    'Kendaraan',
    'Perlengkapan',
    'Aksesoris',
    'Lainnya',
  ];

  final _formKey = GlobalKey<FormState>();
  late ReportStatus _reportType;
  late TextEditingController _nameCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _dateCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _waCtrl;
  late String _selectedCategory;
  late DateTime _selectedDate;
  ImageProvider? _pickedImage;
  XFile? _pickedFile;
  bool _isSaving = false;

  bool get _isEditMode => widget.initialReport != null;

  @override
  void initState() {
    super.initState();
    final item = widget.initialReport;
    _reportType = item?.status == ReportStatus.ditemukan
        ? ReportStatus.ditemukan
        : ReportStatus.hilang;
    _selectedCategory = item != null && _categories.contains(item.category)
        ? item.category
        : _categories.first;
    _selectedDate = item?.date ?? DateTime.now();

    _nameCtrl = TextEditingController(text: item?.title ?? '');
    _locationCtrl = TextEditingController(text: item?.location ?? '');
    _dateCtrl = TextEditingController(text: _formatDate(_selectedDate));
    _descCtrl = TextEditingController(text: item?.description ?? '');
    _waCtrl = TextEditingController(
      text: item?.reporterWhatsapp ?? widget.activeUser.whatsapp,
    );

    if (item?.imageUrl != null && item!.imageUrl!.isNotEmpty) {
      _pickedImage = NetworkImage(item.imageUrl!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _dateCtrl.dispose();
    _descCtrl.dispose();
    _waCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text = _formatDate(picked);
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pickedFile = picked;
      _pickedImage = FileImage(File(picked.path));
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final existing = widget.initialReport;
    final reportId = existing?.id ?? 'LF-${DateTime.now().millisecondsSinceEpoch}';
    String? imageUrl = _pickedImage == null ? null : existing?.imageUrl;

    if (_pickedFile != null) {
      if (Firebase.apps.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.ref('reports/$reportId.jpg');
          await ref.putFile(File(_pickedFile!.path));
          imageUrl = await ref.getDownloadURL();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal mengunggah foto: $e')),
            );
            setState(() => _isSaving = false);
          }
          return;
        }
      } else {
        imageUrl = _pickedFile!.path;
      }
    }

    if (!mounted) return;
    final report = ItemReport(
      id: reportId,
      title: _nameCtrl.text.trim(),
      category: _selectedCategory,
      location: _locationCtrl.text.trim(),
      date: _selectedDate,
      description: _descCtrl.text.trim(),
      status: existing?.status == ReportStatus.selesai
          ? ReportStatus.selesai
          : _reportType,
      reporterName: existing?.reporterName ?? widget.activeUser.name,
      reporterNim: existing?.reporterNim ?? widget.activeUser.nim,
      reporterWhatsapp: _waCtrl.text.trim(),
      imageUrl: imageUrl,
    );

    setState(() => _isSaving = false);
    widget.onSave(report);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Laporan' : 'Buat Laporan Baru'),
        actions: [
          IconButton.outlined(
            onPressed: widget.onToggleTheme,
            tooltip: 'Ubah tema terang atau gelap',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Tipe Laporan (Wajib)', style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            SegmentedButton<ReportStatus>(
              segments: const [
                ButtonSegment(
                  value: ReportStatus.hilang,
                  label: Text('Hilang'),
                  icon: Icon(Icons.search_off_outlined),
                ),
                ButtonSegment(
                  value: ReportStatus.ditemukan,
                  label: Text('Ditemukan'),
                  icon: Icon(Icons.inventory_2_outlined),
                ),
              ],
              selected: {_reportType},
              onSelectionChanged: (selection) {
                setState(() => _reportType = selection.first);
              },
            ),
            const SizedBox(height: 16),
            ImagePickerBox(
              imageProvider: _pickedImage,
              onPickImage: _pickImage,
              onRemoveImage: _pickedImage == null
                  ? null
                  : () => setState(() => _pickedImage = null),
            ),
            const SizedBox(height: 16),
            Text('Nama Barang *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                hintText: 'Misal: KTM ITS / Kunci Motor Honda',
                helperText: 'Wajib diisi dengan nama barang yang jelas dan spesifik',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama barang wajib diisi sebelum menyimpan laporan.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Kategori *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCategory = v);
              },
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Kategori wajib dipilih.' : null,
            ),
            const SizedBox(height: 16),
            Text('Lokasi Kejadian *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                hintText: 'Misal: Gedung Rektorat / Perpustakaan ITS',
                prefixIcon: Icon(Icons.location_on_outlined, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Lokasi kejadian di area kampus wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Tanggal Kejadian *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            TextFormField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Tanggal kejadian wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Deskripsi Ciri-Ciri Barang *',
                style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Jelaskan warna, merek, stiker, atau ciri khusus barang...',
                helperText: 'Membantu mahasiswa lain mengenali barang dengan cepat',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Deskripsi ciri-ciri barang wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Kontak Pelapor / WhatsApp *',
                style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            TextFormField(
              controller: _waCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.call_outlined, size: 20),
                helperText:
                    'Otomatis terisi dari akun aktif ${widget.activeUser.name} (${widget.activeUser.nim})',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nomor WhatsApp pelapor wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _submit,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Laporan'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
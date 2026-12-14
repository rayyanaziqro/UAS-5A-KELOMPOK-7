import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/database_helper.dart';
import '../../models/court.dart';
import '../../utils/app_theme.dart';

class AdminCourtFormScreen extends StatefulWidget {
  final CourtModel? court;

  const AdminCourtFormScreen({super.key, this.court});

  @override
  State<AdminCourtFormScreen> createState() => _AdminCourtFormScreenState();
}

class _AdminCourtFormScreenState extends State<AdminCourtFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _facilitiesController = TextEditingController();
  final _imageController = TextEditingController();

  String _status = 'Tersedia';
  bool _isSaving = false;

  final List<String> _statusOptions = ['Tersedia', 'Perawatan'];

  @override
  void initState() {
    super.initState();
    final existing = widget.court;
    if (existing != null) {
      _nameController.text = existing.name;
      _descController.text = existing.description;
      _priceController.text = existing.price.toString();
      _facilitiesController.text = existing.facilities;
      _imageController.text = existing.image;
      _status = _statusOptions.contains(existing.status)
          ? existing.status
          : 'Tersedia';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _facilitiesController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveCourt() async {
    if (!_formKey.currentState!.validate()) return;

    final int? parsedPrice = int.tryParse(_priceController.text.trim());
    if (parsedPrice == null || parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga per jam harus berupa angka > 0.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final courtData = CourtModel(
      id: widget.court?.id,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      price: parsedPrice,
      facilities: _facilitiesController.text.trim(),
      image: _imageController.text.trim(),
      status: _status,
    );

    try {
      if (widget.court == null) {
        await DatabaseHelper.instance.insertCourt(courtData);
      } else {
        await DatabaseHelper.instance.updateCourt(courtData);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.court == null
                ? 'Lapangan baru berhasil ditambahkan.'
                : 'Data lapangan berhasil diperbarui.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan lapangan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.court != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Lapangan' : 'Tambah Lapangan Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Lapangan *',
                hintText: 'Contoh: Court A - Indoor Premium',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Nama lapangan wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Harga per Jam (Rp) *',
                hintText: 'Contoh: 150000',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Harga wajib diisi';
                }
                final n = int.tryParse(val.trim());
                if (n == null || n <= 0) {
                  return 'Masukkan nominal harga yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _status,
              dropdownColor: AppTheme.darkSurface,
              decoration: const InputDecoration(
                labelText: 'Status Lapangan',
              ),
              items: _statusOptions
                  .map(
                    (s) => DropdownMenuItem<String>(
                      value: s,
                      child: Text(s),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _status = val);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _facilitiesController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Fasilitas',
                hintText: 'Contoh: AC, Lampu LED, Locker, Shower, WiFi',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Fasilitas wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Lapangan',
                hintText: 'Jelaskan kondisi permukaan, pencahayaan, atau area...',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageController,
              decoration: const InputDecoration(
                labelText: 'URL / Path Gambar (Opsional)',
                hintText: 'Kosongkan jika belum menggunakan gambar',
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveCourt,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.darkBg,
                        ),
                      )
                    : Text(
                        isEdit ? 'Simpan Perubahan' : 'Simpan Lapangan',
                        style: const TextStyle(fontSize: 15),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

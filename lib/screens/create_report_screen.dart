import 'package:flutter/material.dart';
import '../models/lost_item.dart';
import '../services/lost_item_service.dart';

/// Halaman Buat Laporan Barang
class CreateReportScreen extends StatefulWidget {
  final ValueChanged<LostItem>? onCreated;
  const CreateReportScreen({super.key, this.onCreated});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  // Koordinat LBS
  double _latitude = -6.1754;
  double _longitude = 106.8272;
  bool _locationCaptured = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // Simulasi ambil koordinat lokasi (LBS)
  void _captureLocation() {
    setState(() {
      // Koordinat kampus contoh — pada implementasi nyata gunakan geolocator
      _latitude = -6.1754 + (DateTime.now().millisecond % 100) * 0.0001;
      _longitude = 106.8272 + (DateTime.now().second % 60) * 0.0001;
      _locationCaptured = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Koordinat diambil: ${_latitude.toStringAsFixed(4)}, '
          '${_longitude.toStringAsFixed(4)}',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_locationCaptured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ambil koordinat lokasi terlebih dahulu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final item = await LostItemService.createItem(
        itemName: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
      );
      widget.onCreated?.call(item); // ← kirim ke HomeScreen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Laporan "${item.itemName}" berhasil dibuat!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('#145 | Buat Laporan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nama barang
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang *',
                  hintText: 'Contoh: Flashdisk Kingston 32GB',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama barang wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Deskripsi
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Ciri-Ciri *',
                  hintText: 'Contoh: Warna hitam, berisi data skripsi',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              const Text(
                'Lokasi Terakhir (LBS)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(
                    _locationCaptured
                        ? Icons.check_circle_outline
                        : Icons.location_on_outlined,
                    color: _locationCaptured ? Colors.green : Colors.orange,
                  ),
                  label: Text(
                    _locationCaptured
                        ? '${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)}'
                        : 'Ambil Koordinat Lokasi',
                    style: TextStyle(
                      color: _locationCaptured ? Colors.green : Colors.orange,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: _locationCaptured ? Colors.green : Colors.orange,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _captureLocation,
                ),
              ),
              const SizedBox(height: 32),

              // Tombol kirim
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(_isLoading ? 'Mengirim...' : 'Kirim Laporan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _isLoading ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

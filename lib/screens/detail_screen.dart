import 'package:flutter/material.dart';
import '../models/lost_item.dart';
import '../services/lost_item_service.dart';

/// Halaman detail Barang
class DetailScreen extends StatefulWidget {
  final LostItem item;
  final ValueChanged<LostItem> onItemUpdated;

  const DetailScreen({
    super.key,
    required this.item,
    required this.onItemUpdated,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late LostItem _item;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _toggleStatus() async {
    setState(() => _isLoading = true);
    try {
      final updated = await LostItemService.toggleStatus(_item);
      setState(() => _item = updated);
      widget.onItemUpdated(updated); // ← update list di HomeScreen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Status: ${updated.isFound ? "Ditemukan ✅" : "Hilang ❌"}',
            ),
            backgroundColor: updated.isFound ? Colors.green : Colors.orange,
          ),
        );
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
    final isFound = _item.isFound;
    final statusColor = isFound ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: Text('#145 | Detail #${_item.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.orange.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _item.itemName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isFound ? 'Ditemukan' : 'Hilang',
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _InfoRow(label: 'ID', value: '${_item.id}'),
                    _InfoRow(label: 'Nama', value: _item.itemName),
                    _InfoRow(label: 'Deskripsi', value: _item.description),
                    _InfoRow(
                      label: 'Koordinat',
                      value:
                          '${_item.latitude.toStringAsFixed(4)}, '
                          '${_item.longitude.toStringAsFixed(4)}',
                    ),
                    _InfoRow(
                      label: 'Status',
                      value: isFound ? 'Ditemukan' : 'Hilang',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol ubah status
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
                    : Icon(
                        isFound
                            ? Icons.search
                            : Icons.check_circle_outline,
                      ),
                label: Text(
                  _isLoading
                      ? 'Memperbarui...'
                      : isFound
                          ? 'Tandai sebagai Hilang'
                          : 'Tandai sebagai Ditemukan',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFound ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isLoading ? null : _toggleStatus,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

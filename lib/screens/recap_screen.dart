import 'package:flutter/material.dart';
import '../models/lost_item.dart';
import '../services/lost_item_service.dart';

/// Halaman Rekapitulasi
class RecapScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;
  final String locale;
  final ValueChanged<String> onChangeLocale;

  const RecapScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.locale,
    required this.onChangeLocale,
  });

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  late Future<List<LostItem>> _futureItems;

  @override
  void initState() {
    super.initState();
    _futureItems = LostItemService.getItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('#145 | Rekapitulasi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // profil
            Card(
              color: Colors.orange.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.orange,
                      child: const Text(
                        '#',
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mahasiswa',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('NIM: 145', style: TextStyle(fontSize: 14)),
                          Text(
                            'Aplikasi Lost & Found Kampus',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            //Rekapitulasi
            const Text(
              'Statistik Laporan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<LostItem>>(
              future: _futureItems,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? [];
                final hilang = items.where((i) => !i.isFound).length;
                final ditemukan = items.where((i) => i.isFound).length;
                return Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Hilang',
                        count: hilang,
                        color: Colors.red,
                        icon: Icons.search_off,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Ditemukan',
                        count: ditemukan,
                        color: Colors.green,
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Total',
                        count: items.length,
                        color: Colors.orange,
                        icon: Icons.list_alt,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Pengaturan Bahasa 
            const Text(
              'Bahasa / Language',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _LangButton(
                    label: 'indonesia',
                    isSelected: widget.locale == 'id',
                    onTap: () => widget.onChangeLocale('id'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LangButton(
                    label: 'English',
                    isSelected: widget.locale == 'en',
                    onTap: () => widget.onChangeLocale('en'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // pengaturan
            const Text(
              'Tampilan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                secondary: Icon(
                  widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: Colors.orange,
                ),
                title: Text(
                  widget.isDarkMode ? 'Mode Gelap' : 'Mode Terang',
                ),
                value: widget.isDarkMode,
                activeColor: Colors.orange,
                onChanged: widget.onToggleTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade300,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}

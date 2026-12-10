import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lost_item.dart';

class LostItemService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  // NIM 145
  static const int nim = 145;
  static const List<Map<String, String>> _seedItems = [
    {
      'itemName': 'KTM',
      'description': 'KTM bertali merah warna biru, nama tertera di bagian depan. Ditemukan di dekat kantin lantai 1',
    },
    {
      'itemName': 'Tumbler',
      'description': 'Tumbler stainless steel, warna hitam bertuliskan "Hydro Flask", tertinggal di ruang kelas KBA203',
    },
    {
      'itemName': 'Flashdisk',
      'description': 'Flashdisk warna merah ukuran 32GB, Tertinggal di Lab Komputer 3',
    },
    {
      'itemName': 'Kunci Motor',
      'description': 'Kunci motor dengan gantungan warna kuning, ditemukan di area parkir gedung b',
    },
    {
      'itemName': 'Dompet Kulit Cokelat',
      'description': 'Dompet kulit warna cokelat berisi ktp dan kartu atm. ditemukan di perpustakaan lantai 2',
    },
  ];

  // get laporan awal dari REST API
  static Future<List<LostItem>> getItems() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/comments?_limit=5'),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data: ${response.statusCode}');
    }
    final List<dynamic> data = jsonDecode(response.body);
    return List.generate(data.length, (i) {
      final json = data[i] as Map<String, dynamic>;
      final seed = _seedItems[i % _seedItems.length];
      return LostItem(
        id: json['id'] as int? ?? (i + 1),
        itemName: seed['itemName']!,
        description: seed['description']!,
        isFound: false,
        latitude: -6.1754 + i * 0.0010,
        longitude: 106.8272 + i * 0.0010,
      );
    });
  }

  // POST laporan baru
  static Future<LostItem> createItem({
    required String itemName,
    required String description,
    required double latitude,
    required double longitude,
  }) async {
    final body = jsonEncode({
      'name': '#$nim | $itemName', // NIM Ganjil: NIM di judul
      'body': description,
      'isFound': false,
      'latitude': latitude,
      'longitude': longitude,
      'postId': 1,
    });

    final response = await http.post(
      Uri.parse('$_baseUrl/comments'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 201) {
      throw Exception('Gagal POST data: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    // return item dengan field yang bersih
    return LostItem(
      id: json['id'] as int? ?? 0,
      itemName: itemName,
      description: description,
      isFound: false,
      latitude: latitude,
      longitude: longitude,
    );
  }

  // delete laporan berdasarkan id
  static Future<void> deleteItem(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/comments/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal DELETE id $id: ${response.statusCode}');
    }
  }

  // ubah status isFound
  static Future<LostItem> toggleStatus(LostItem item) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/comments/${item.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'isFound': !item.isFound}),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal update status: ${response.statusCode}');
    }
    return item.copyWith(isFound: !item.isFound);
  }
}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/bencana.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    } else {
      return 'http://10.0.2.2:8000/api';
    }
  }

  // GET
  static Future<List<Bencana>> getBencana() async {
    final response = await http.get(Uri.parse('$baseUrl/bencana'));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List data = jsonData['data'];
      return data.map((e) => Bencana.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil data bencana');
    }
  }

  // POST
  static Future<bool> addBencana({
    required String jenisBencana,
    required double latitude,
    required double longitude,
    String? keterangan,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bencana'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'jenis_bencana': jenisBencana,
        'latitude': latitude,
        'longitude': longitude,
        'keterangan': keterangan,
      }),
    );

    return response.statusCode == 201;
  }

  // PUT
  static Future<bool> updateBencana({
    required int id,
    required String jenisBencana,
    required double latitude,
    required double longitude,
    String? keterangan,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bencana/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'jenis_bencana': jenisBencana,
        'latitude': latitude,
        'longitude': longitude,
        'keterangan': keterangan,
      }),
    );

    return response.statusCode == 200;
  }

  // DELETE
  static Future<bool> deleteBencana(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/bencana/$id'),
    );
    return response.statusCode == 200;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/api_service.dart';

class AddBencanaScreen extends StatefulWidget {
  const AddBencanaScreen({super.key});

  @override
  State<AddBencanaScreen> createState() => _AddBencanaScreenState();
}

class _AddBencanaScreenState extends State<AddBencanaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController jenisCtrl = TextEditingController();
  final TextEditingController ketCtrl = TextEditingController();

  LatLng? selectedPoint;
  bool loading = false;

  void submit() async {
    if (!_formKey.currentState!.validate() || selectedPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih titik di peta')),
      );
      return;
    }

    setState(() => loading = true);

    final success = await ApiService.addBencana(
      jenisBencana: jenisCtrl.text,
      latitude: selectedPoint!.latitude,
      longitude: selectedPoint!.longitude,
      keterangan: ketCtrl.text,
    );

    setState(() => loading = false);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan data')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Titik Bencana')),
      body: Column(
        children: [
          // PETA PILIH TITIK
          SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(-2.5489, 118.0149),
                initialZoom: 5,
                onTap: (tapPos, point) {
                  setState(() {
                    selectedPoint = point;
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.example.peta_bencana',
                ),
                if (selectedPoint != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selectedPoint!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      )
                    ],
                  ),
              ],
            ),
          ),

          // FORM
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: jenisCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Jenis Bencana'),
                      validator: (v) =>
                          v!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    TextFormField(
                      controller: ketCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Keterangan'),
                    ),
                    const SizedBox(height: 10),
                    if (selectedPoint != null)
                      Text(
                        'Lat: ${selectedPoint!.latitude}, Lng: ${selectedPoint!.longitude}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: loading ? null : submit,
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('SIMPAN'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

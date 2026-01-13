import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/bencana.dart';
import '../services/api_service.dart';
import 'add_bencana_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<Bencana> bencanaList = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final data = await ApiService.getBencana();
    setState(() {
      bencanaList = data;
    });
  }

  void showBencanaList() async {
    final list = await ApiService.getBencana();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final b = list[i];
              return ListTile(
                leading: const Icon(Icons.warning),
                title: Text(b.jenisBencana),
                subtitle: Text(b.keterangan),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orange),
                      onPressed: () {
                        Navigator.pop(context);
                        showEditDialog(b);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Hapus Data'),
                            content: const Text('Yakin hapus bencana ini?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Batal')),
                              ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Hapus')),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await ApiService.deleteBencana(b.id);
                          if (!mounted) return;
                          Navigator.pop(context);
                          loadData();
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void showEditDialog(Bencana b) {
    final jenisCtrl = TextEditingController(text: b.jenisBencana);
    final ketCtrl = TextEditingController(text: b.keterangan);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Bencana'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: jenisCtrl,
              decoration: const InputDecoration(labelText: 'Jenis Bencana'),
            ),
            TextFormField(
              controller: ketCtrl,
              decoration: const InputDecoration(labelText: 'Keterangan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ApiService.updateBencana(
                id: b.id,
                jenisBencana: jenisCtrl.text,
                latitude: b.latitude,
                longitude: b.longitude,
                keterangan: ketCtrl.text,
              );
              if (!mounted) return;
              Navigator.pop(context);
              loadData();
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
      appBar: AppBar(title: const Text('Peta Titik Bencana')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(-2.5489, 118.0149),
          initialZoom: 5,
        ),
        children: [
          // Tile OpenStreetMap
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.peta_bencana',
          ),

          // Marker
          MarkerLayer(
            markers: bencanaList.map((b) {
              return Marker(
                point: LatLng(b.latitude, b.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(b.jenisBencana),
                        content: Text(b.keterangan),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'list',
            child: const Icon(Icons.list),
            onPressed: () => showBencanaList(),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add',
            child: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddBencanaScreen()),
              );
              if (result == true) {
                loadData(); // refresh marker
              }
            },
          ),
        ],
      ),
    );
  }
}

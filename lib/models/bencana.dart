class Bencana {
  final int id;
  final String jenisBencana;
  final double latitude;
  final double longitude;
  final String keterangan;

  Bencana({
    required this.id,
    required this.jenisBencana,
    required this.latitude,
    required this.longitude,
    required this.keterangan,
  });

  factory Bencana.fromJson(Map<String, dynamic> json) {
    return Bencana(
      id: json['id'],
      jenisBencana: json['jenis_bencana'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      keterangan: json['keterangan'] ?? '',
    );
  }
}

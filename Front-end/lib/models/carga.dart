class Carga {
  int? id;
  String descricao;
  double peso;
  String tipoCarga;
  int caminhaoId;

  Carga({
    this.id,
    required this.descricao,
    required this.peso,
    required this.tipoCarga,
    required this.caminhaoId,
  });

  factory Carga.fromJson(Map<String, dynamic> json) {
    return Carga(
      id: json['id'],
      descricao: json['descricao'],
      peso: (json['peso'] as num).toDouble(),
      tipoCarga: json['tipoCarga'],
      caminhaoId: json['caminhaoId'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'descricao': descricao,
      'peso': peso,
      'tipoCarga': tipoCarga,
      'caminhaoId': caminhaoId,
    };

    if (id != null) {
      data['id'] = id!;
    }

    return data;
  }
}

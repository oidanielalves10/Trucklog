class Caminhao {
  final int? id;
  final String placa;
  final String modelo;
  final String motoristaCpf;
  final String tipoReboque;
  final DateTime? horarioLiberacao;

  Caminhao({
    this.id,
    required this.placa,
    required this.modelo,
    required this.motoristaCpf,
    required this.tipoReboque,
    this.horarioLiberacao,
  });

  factory Caminhao.fromJson(Map<String, dynamic> json) {
    return Caminhao(
      id: json['id'],
      placa: json['placa'],
      modelo: json['modelo'],
      motoristaCpf: json['motoristaCpf'],
      tipoReboque: json['tipoReboque'],
      horarioLiberacao: json['horarioLiberacao'] != null
          ? DateTime.parse(json['horarioLiberacao'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'placa': placa,
      'modelo': modelo,
      'motoristaCpf': motoristaCpf,
      'tipoReboque': tipoReboque,
    };

    if (horarioLiberacao != null) {
      data['horarioLiberacao'] = horarioLiberacao!.toIso8601String();
    }

    return data;
  }
}

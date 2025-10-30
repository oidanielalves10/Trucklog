class FilaEspera {
  final int id;
  final int motoristaId;
  final DateTime horaEntrada;
  final DateTime horarioLiberacao;
  final bool emAtendimento;

  FilaEspera({
    required this.id,
    required this.motoristaId,
    required this.horaEntrada,
    required this.horarioLiberacao,
    required this.emAtendimento,
  });

  factory FilaEspera.fromJson(Map<String, dynamic> json) {
    return FilaEspera(
      id: json['id'],
      motoristaId: json['motoristaId'],
      horaEntrada: DateTime.parse(json['horaEntrada']),
      horarioLiberacao: DateTime.parse(json['horarioLiberacao']),
      emAtendimento: json['emAtendimento'],
    );
  }
}

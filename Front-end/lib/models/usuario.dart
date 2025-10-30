class Usuario {
  final String nome;
  final String cpf;
  final String telefone;
  final String placa;
  final String email;

  Usuario({
    required this.nome,
    required this.cpf,
    required this.telefone,
    required this.placa,
    required this.email,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      nome: json['nome'],
      cpf: json['cpf'],
      telefone: json['telefone'],
      placa: json['placa'],
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'cpf': cpf,
      'telefone': telefone,
      'placa': placa,
      'email': email,
    };
  }
}

class Motorista {
  int? id;
  String nome;
  String cpf;
  String telefone;
  String senha;

  Motorista({
    this.id,
    required this.nome,
    required this.cpf,
    required this.telefone,
    required this.senha,
  });

  factory Motorista.fromJson(Map<String, dynamic> json) {
    return Motorista(
      id: json['id'],
      nome: json['nome'],
      cpf: json['cpf'],
      telefone: json['telefone'],
      senha: json['senha'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'nome': nome,
      'cpf': cpf,
      'telefone': telefone,
      'senha': senha,
    };

    return data;
  }
}

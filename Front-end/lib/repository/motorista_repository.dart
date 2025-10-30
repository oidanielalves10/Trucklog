import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:trucklog/models/motorista.dart';
import 'package:trucklog/services/api_config.dart';

class MotoristaRepository {
  /// POST /motorista
  Future<bool> cadastrarMotorista(Motorista motorista) async {
    final url = ApiConfig.uri('/motorista');
    final body = jsonEncode(motorista.toJson());

    print('ℹ️ [POST] $url');
    print('ℹ️ Body: $body');

    try {
      final response = await http.post(
        url,
        headers: const {'Content-Type': 'application/json'},
        body: body,
      );

      print('ℹ️ Status -> ${response.statusCode}');
      print('ℹ️ Resp   -> ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Motorista cadastrado com sucesso!');
        return true;
      } else if (response.statusCode == 409) {
        print('❌ CPF já cadastrado (409).');
        return false;
      } else {
        print('❌ Erro ao cadastrar motorista: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Exceção ao cadastrar motorista: $e');
      return false;
    }
  }

  /// GET /motorista
  Future<List<Motorista>> buscarMotoristas() async {
    final url = ApiConfig.uri('/motorista');
    print('ℹ️ [GET] $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        print('✅ Motoristas carregados: ${jsonList.length}');
        return jsonList.map((e) => Motorista.fromJson(e)).toList();
      } else {
        print('❌ Erro ao buscar motoristas: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exceção ao buscar motoristas: $e');
      return [];
    }
  }

  /// GET /motorista/cpf/{cpf}
  Future<Motorista?> buscarPorCpf(String cpf) async {
    final digits = cpf.replaceAll(RegExp(r'\D'), '');
    final url = ApiConfig.uri('/motorista/cpf/$digits');
    print('ℹ️ [GET] $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final m = Motorista.fromJson(json);
        print('✅ Motorista encontrado: ${m.nome}');
        return m;
      } else if (response.statusCode == 404) {
        print('❌ Motorista não encontrado (404).');
        return null;
      } else {
        print('❌ Erro ao buscar motorista: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Exceção ao buscar por CPF: $e');
      return null;
    }
  }
}

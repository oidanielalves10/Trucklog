import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:trucklog/models/caminhao.dart';
import 'package:trucklog/services/api_config.dart';

class CaminhaoRepository {
  /// POST /caminhao
  Future<bool> cadastrarCaminhao(Caminhao caminhao) async {
    final url = ApiConfig.uri('/caminhao');
    final body = jsonEncode(caminhao.toJson());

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
        print('✅ Caminhão cadastrado com sucesso!');
        return true;
      } else {
        print('❌ Erro ao cadastrar caminhão: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Exceção ao cadastrar caminhão: $e');
      return false;
    }
  }

  /// GET /caminhao
  Future<List<Caminhao>> buscarCaminhoes() async {
    final url = ApiConfig.uri('/caminhao');
    print('ℹ️ [GET] $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        print('✅ Caminhões carregados: ${jsonList.length}');
        return jsonList.map((e) => Caminhao.fromJson(e)).toList();
      } else {
        print('❌ Erro ao buscar caminhões: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exceção ao buscar caminhões: $e');
      return [];
    }
  }

  /// GET /caminhao/sem-carga
  Future<List<Caminhao>> buscarCaminhoesSemCarga() async {
    final url = ApiConfig.uri('/caminhao/sem-carga');
    print('ℹ️ [GET] $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        print('✅ Caminhões sem carga: ${jsonList.length}');
        return jsonList.map((e) => Caminhao.fromJson(e)).toList();
      } else {
        print('❌ Erro ao buscar caminhões sem carga: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exceção ao buscar caminhões sem carga: $e');
      return [];
    }
  }

  /// Utilitário: placas de caminhões sem carga
  Future<List<String>> listarPlacas() async {
    try {
      final caminhoes = await buscarCaminhoesSemCarga();
      final placas = caminhoes.map((c) => c.placa).toList();
      print('✅ Placas disponíveis: ${placas.length}');
      return placas;
    } catch (e) {
      print('❌ Exceção ao listar placas: $e');
      return [];
    }
  }

  /// GET /caminhao/placa/{placa} -> { id, ... }
  Future<int?> buscarIdPorPlaca(String placa) async {
    final url = ApiConfig.uri('/caminhao/placa/$placa');
    print('ℹ️ [GET] $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final id = json is Map<String, dynamic> ? json['id'] as int? : null;
        print('✅ ID do caminhão para placa $placa: $id');
        return id;
      } else if (response.statusCode == 404) {
        print('❌ Caminhão com placa $placa não encontrado (404).');
        return null;
      } else {
        print('❌ Erro ao buscar caminhão por placa: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Exceção ao buscar ID por placa: $e');
      return null;
    }
  }

  /// DELETE /caminhao/{placa}
  Future<bool> deletarCaminhaoPorPlaca(String placa) async {
    final url = ApiConfig.uri('/caminhao/$placa');
    print('ℹ️ [DELETE] $url');

    try {
      final response = await http.delete(url);

      if (response.statusCode == 204) {
        print('✅ Caminhão $placa deletado com sucesso!');
        return true;
      } else if (response.statusCode == 404) {
        print('❌ Caminhão $placa não encontrado para deletar.');
        return false;
      } else {
        print('❌ Erro ao deletar caminhão ($placa): ${response.statusCode}');
        print('ℹ️ Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Exceção na requisição DELETE: $e');
      return false;
    }
  }

  /// POST /caminhao/liberar/{id}
  Future<bool> liberarCaminhao(int caminhaoId) async {
    final url = ApiConfig.uri('/caminhao/liberar/$caminhaoId');
    print('🚛 [POST] Liberar caminhão: $url');

    try {
      final response = await http.post(url);

      print('ℹ️ Status -> ${response.statusCode}');
      print('ℹ️ Body   -> ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Caminhão liberado para descarga!');
        return true;
      } else {
        print('❌ Falha ao liberar caminhão: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Exceção ao liberar caminhão: $e');
      return false;
    }
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:trucklog/models/carga.dart';
import 'package:trucklog/services/api_config.dart';

class CargaRepository {
  /// POST /carga
  Future<bool> cadastrarCarga(Carga carga) async {
    final url = ApiConfig.uri('/carga');
    final jsonBody = jsonEncode(carga.toJson());

    print('ℹ️ [POST] $url');
    print('ℹ️ Body: $jsonBody');

    try {
      final response = await http.post(
        url,
        headers: const {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      print('ℹ️ Status -> ${response.statusCode}');
      print('ℹ️ Resp   -> ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Carga cadastrada com sucesso!');
        return true;
      } else {
        print('❌ Erro ao cadastrar carga: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Exceção ao cadastrar carga: $e');
      return false;
    }
  }
}

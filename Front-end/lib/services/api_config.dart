enum ApiEnv { casa, fema }

class ApiConfig {
  /// Ambiente atual (altere aqui para trocar entre casa e FEMA)
  static ApiEnv env = ApiEnv.fema;

  /// IP por ambiente
  static const Map<ApiEnv, String> _ips = {
    ApiEnv.casa: '192.168.100.183', // IP da sua rede em casa
    ApiEnv.fema: '10.0.2.2', // IP do host (notebook) quando usa emulador
  };

  /// Porta usada pela API
  static const String port = '8080';

  /// Base URL para o ambiente atual
  static String get base => 'http://${_ips[env]}:$port';

  /// Rotas base
  static String get caminhao => '$base/caminhao';
  static String get motorista => '$base/motorista';
  static String get carga => '$base/carga';
  static String get filaEspera => '$base/fila-espera';

  /// Helper para montar [Uri] de forma segura
  static Uri uri(String path) {
    if (!path.startsWith('/')) path = '/$path';
    return Uri.parse('$base$path');
  }
}

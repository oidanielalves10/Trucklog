class NomeFormatado {
  static const Map<String, String> tipoReboque = {
    'CARRETA_LS': 'Carreta LS',
    'CARRETA_4_EIXOS': 'Carreta 4 Eixos',
    'BITREM_7_EIXOS': 'Bitrem 7 Eixos',
    'BITREM_9_EIXOS': 'Bitrem 9 Eixos',
    'RODOTREM_9_EIXOS': 'Rodotrem 9 Eixos',
  };

  static const Map<String, String> tipoCarga = {
    'MILHO': 'Milho',
    'SOJA': 'Soja',
    'ACUCAR': 'Açúcar',
    'FARELO_DE_SOJA': 'Farelo de Soja',
  };

  static String reboque(String valor) {
    return tipoReboque[valor] ?? valor;
  }

  static String carga(String valor) {
    return tipoCarga[valor] ?? valor;
  }
}

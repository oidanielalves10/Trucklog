import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:collection/collection.dart';
import 'package:trucklog/models/caminhao.dart';
import 'package:trucklog/models/motorista.dart';
import 'package:trucklog/models/carga.dart';
import 'package:trucklog/utils/nome_formatado.dart';
import 'package:trucklog/services/api_config.dart';

class TelaListaCaminhoes extends StatefulWidget {
  const TelaListaCaminhoes({super.key});

  @override
  State<TelaListaCaminhoes> createState() => _TelaListaCaminhoesState();
}

class _TelaListaCaminhoesState extends State<TelaListaCaminhoes> {
  List<Caminhao> caminhoes = [];
  List<Motorista> motoristas = [];
  List<Carga> cargas = [];

  bool carregando = true;
  Timer? _timer;
  final Set<String> _jaLiberados = {};

  Duration _serverSkew = Duration.zero;
  DateTime get _nowSrv => DateTime.now().add(_serverSkew);

  @override
  void initState() {
    super.initState();
    carregarDados();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = _nowSrv;
      for (var cam in caminhoes) {
        final resto =
            cam.horarioLiberacao?.toLocal().difference(now).inSeconds ?? 0;
        if (resto <= 0 && !_jaLiberados.contains(cam.placa)) {
          _jaLiberados.add(cam.placa);
          liberarVeiculo(cam.placa);
        }
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> carregarDados() async {
    setState(() => carregando = true);
    try {
      final respCaminhoes = await http.get(ApiConfig.uri('/caminhao'));
      final respMotoristas = await http.get(ApiConfig.uri('/motorista'));
      final respCargas = await http.get(ApiConfig.uri('/carga'));

      if (respCaminhoes.statusCode != 200 ||
          respMotoristas.statusCode != 200 ||
          respCargas.statusCode != 200) {
        throw Exception(
          'Status => cam: ${respCaminhoes.statusCode}, mot: ${respMotoristas.statusCode}, car: ${respCargas.statusCode}',
        );
      }

      final srvDateStr = respCaminhoes.headers['date'];
      if (srvDateStr != null) {
        try {
          final serverNowUtc = HttpDate.parse(srvDateStr).toLocal();
          final clientNow = DateTime.now();
          _serverSkew = serverNowUtc.difference(clientNow);
          debugPrint('🕒 Ajuste de tempo aplicado: $_serverSkew');
        } catch (e) {
          _serverSkew = Duration.zero;
        }
      }

      final dataCaminhoes = jsonDecode(respCaminhoes.body) as List<dynamic>;
      final dataMotoristas = jsonDecode(respMotoristas.body) as List<dynamic>;
      final dataCargas = jsonDecode(respCargas.body) as List<dynamic>;

      if (!mounted) return;
      setState(() {
        caminhoes = dataCaminhoes.map((e) => Caminhao.fromJson(e)).toList();
        motoristas = dataMotoristas.map((e) => Motorista.fromJson(e)).toList();
        cargas = dataCargas.map((e) => Carga.fromJson(e)).toList();

        caminhoes.sort((a, b) {
          final ah = a.horarioLiberacao, bh = b.horarioLiberacao;
          if (ah == null && bh == null) return 0;
          if (ah == null) return 1;
          if (bh == null) return -1;
          return ah.compareTo(bh);
        });

        carregando = false;
      });
    } catch (e) {
      debugPrint('❌ Erro ao carregar dados: $e');
      if (!mounted) return;
      setState(() => carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar dados da fila.')),
      );
    }
  }

  Future<void> liberarVeiculo(String placa) async {
    try {
      final resp = await http.delete(ApiConfig.uri('/caminhao/$placa'));
      if (resp.statusCode == 204) {
        if (!mounted) return;
        setState(() => caminhoes.removeWhere((c) => c.placa == placa));
      } else {
        debugPrint('Falha ao liberar veículo $placa: ${resp.statusCode}');
      }
    } catch (e) {
      debugPrint('Erro ao liberar veículo: $e');
    }
  }

  Color _corTempo(int seg) {
    if (seg > 30) return Colors.green;
    if (seg > 10) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        centerTitle: true,
        title: const Text(
          'Caminhões na Fila',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: carregarDados,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: caminhoes.isEmpty
          ? const Center(
              child: Text(
                'Fila de caminhões vazia.',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: caminhoes.length,
              itemBuilder: (ctx, i) {
                final cam = caminhoes[i];
                final motor = motoristas.firstWhere(
                  (m) => m.cpf == cam.motoristaCpf,
                  orElse: () => Motorista(
                    id: 0,
                    nome: 'Desconhecido',
                    cpf: '',
                    telefone: '',
                    senha: '',
                  ),
                );
                final carga = cargas.firstWhereOrNull(
                  (c) => c.caminhaoId == cam.id,
                );

                final now = _nowSrv;
                final segs =
                    cam.horarioLiberacao?.toLocal().difference(now).inSeconds ??
                    0;
                final seg = segs > 0 ? segs : 0;
                final cor = _corTempo(seg);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: IconButton(
                      icon: const Icon(
                        Icons.local_shipping,
                        size: 30,
                        color: Colors.teal,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Informações do Motorista'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Nome: ${motor.nome}'),
                                Text('CPF: ${motor.cpf}'),
                                Text('Telefone: ${motor.telefone}'),
                                Text('Caminhão: ${cam.modelo}'),
                                Text(
                                  'Reboque: ${NomeFormatado.reboque(cam.tipoReboque)}',
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Fechar'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    title: Text('Motorista: ${motor.nome}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Placa: ${cam.placa}'),
                        if (carga != null)
                          Text(
                            'Carga: ${NomeFormatado.carga(carga.tipoCarga)}',
                          ),
                        Text(
                          'Liberação em $seg segundo${seg == 1 ? '' : 's'}',
                          style: TextStyle(
                            color: cor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

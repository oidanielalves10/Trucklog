import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';

import 'package:trucklog/screens/tela_de_login.dart';
import 'package:trucklog/screens/tela_perfil_motorista.dart';
import 'package:trucklog/services/api_config.dart';
import '../services/notification_service.dart';

// ✅ ADICIONE este import (ajuste o caminho se necessário)
import 'package:trucklog/utils/nome_formatado.dart';

class TelaInicioMotorista extends StatefulWidget {
  final String nomeUsuario;
  final String cpfMotorista;

  const TelaInicioMotorista({
    super.key,
    required this.nomeUsuario,
    required this.cpfMotorista,
  });

  @override
  State<TelaInicioMotorista> createState() => _TelaInicioMotoristaState();
}

class _TelaInicioMotoristaState extends State<TelaInicioMotorista> {
  bool carregando = true;
  bool possuiAgendamento = false;
  String? produto;
  String? dataEntrada;
  String? veiculo;
  String? dataLiberacao;
  int? posicaoFila;

  int _paginaAtual = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    buscarAgendamento();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _navegar(int index) {
    setState(() => _paginaAtual = index);
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TelaPerfilMotorista(
            nome: widget.nomeUsuario,
            cpf: widget.cpfMotorista,
          ),
        ),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TelaDeLogin()),
      );
    }
  }

  Future<void> buscarAgendamento() async {
    setState(() => carregando = true);

    final url = ApiConfig.uri(
      '/fila-espera/detalhado/cpf/${widget.cpfMotorista}',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body) as Map<String, dynamic>;

        if (!mounted) return;
        setState(() {
          possuiAgendamento = true;

          // ✅ FORMATA a carga aqui usando seu util
          final tipo = (dados['tipoCarga'] as String?) ?? '';
          produto = NomeFormatado.carga(tipo);

          dataEntrada = dados['horaEntrada'] as String? ?? '';
          veiculo = dados['placaVeiculo'] as String? ?? '';
          dataLiberacao = dados['horarioLiberacao'] as String?;
          posicaoFila = dados['posicaoNaFila'] as int?;
          carregando = false;
        });

        // Reinicia o timer para checar liberação
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          final agora = DateTime.now();
          final liberacao = DateTime.tryParse(dataLiberacao ?? '');
          if (liberacao != null && agora.isAfter(liberacao)) {
            final notificationId =
                DateTime.now().millisecondsSinceEpoch.remainder(100000);
            NotificationService.showReleaseNow(
              id: notificationId,
              motorista: widget.nomeUsuario,
            );

            if (!mounted) return;
            setState(() => possuiAgendamento = false);
            _timer?.cancel();
          }
        });
      } else {
        if (!mounted) return;
        setState(() {
          possuiAgendamento = false;
          carregando = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        possuiAgendamento = false;
        carregando = false;
      });
    }
  }

  String formatarData(String iso) {
    final dt = DateTime.tryParse(iso) ?? DateTime.now();
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String formatarHora(String iso) {
    final dt = DateTime.tryParse(iso) ?? DateTime.now();
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF00796B), Color(0xFF26A69A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Olá, ${widget.nomeUsuario} 👋',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        possuiAgendamento
                            ? 'Tudo certo com o seu agendamento. 👍'
                            : 'Estamos prontos quando você estiver. 🚛',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: possuiAgendamento
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_shipping,
                                    size: 24,
                                    color: Colors.teal,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    // ✅ produto já vem formatado
                                    'Carga: ${produto ?? '-'}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('Entrada: ${formatarData(dataEntrada!)}'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_shipping_outlined,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('Placa: $veiculo'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.format_list_numbered,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('Posição na fila: ${posicaoFila ?? '-'}º'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Liberado às ${formatarHora(dataLiberacao!)}',
                                    style: TextStyle(
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : CarouselSlider(
                            options: CarouselOptions(
                              height: 180,
                              autoPlay: true,
                              autoPlayInterval: const Duration(seconds: 5),
                              enlargeCenterPage: true,
                              viewportFraction: 1.0,
                            ),
                            items: const [
                              _CardInfo(
                                icon: Icons.hourglass_empty,
                                color: Colors.orange,
                                title: 'Nenhum agendamento por enquanto.',
                                subtitle:
                                    'Fique tranquilo, avisaremos quando sua vez chegar.',
                              ),
                              _CardInfo(
                                icon: Icons.warning_amber_rounded,
                                color: Colors.redAccent,
                                title: 'Se beber, não dirija.',
                                subtitle:
                                    'A sua vida e a dos outros valem muito!',
                              ),
                            ],
                          ),
                  ),
                ),
                const Spacer(),
              ],
            ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _paginaAtual,
          onTap: _navegar,
          selectedItemColor: Colors.teal.shade800,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 28),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline, size: 28),
              label: 'Perfil',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.logout, size: 26),
              label: 'Sair',
            ),
          ],
        ),
      ),
    );
  }
}

class _CardInfo extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _CardInfo({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 50),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

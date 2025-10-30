import 'package:flutter/material.dart';
import 'package:trucklog/repository/caminhao_repository.dart';
import 'package:trucklog/screens/tela_cadastrar_caminhao.dart';
import 'package:trucklog/screens/tela_lista_caminhoes.dart';
import 'package:trucklog/screens/tela_cadastrar_carga.dart'; // <= Novo import

class TelaAdministrador extends StatelessWidget {
  const TelaAdministrador({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text('Painel do Administrador'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 4,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BotaoAdministrador(
                texto: 'Ver caminhões',
                icone: Icons.local_shipping_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TelaListaCaminhoes(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              BotaoAdministrador(
                texto: 'Cadastrar caminhão',
                icone: Icons.add_circle_outline,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TelaCadastrarCaminhao(
                        caminhaoRepository: CaminhaoRepository(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              BotaoAdministrador(
                texto: 'Cadastrar carga',
                icone: Icons.inventory_2_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TelaCadastrarCarga(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BotaoAdministrador extends StatelessWidget {
  final String texto;
  final IconData icone;
  final VoidCallback onPressed;

  const BotaoAdministrador({
    super.key,
    required this.texto,
    required this.icone,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icone, size: 28),
      label: Text(
        texto,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:trucklog/screens/tela_administrador.dart';
import 'package:trucklog/screens/tela_motorista.dart';
import 'package:trucklog/services/api_config.dart';

class FormularioDeLogin extends StatefulWidget {
  const FormularioDeLogin({super.key});

  @override
  State<FormularioDeLogin> createState() => _FormularioDeLoginState();
}

class _FormularioDeLoginState extends State<FormularioDeLogin> {
  final TextEditingController _usuarioController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();

  bool _enviando = false;

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _fazerLogin() async {
    final usuarioRaw = _usuarioController.text.trim();
    final senha = _senhaController.text.trim();

    // Admin local (atalho)
    if (usuarioRaw == 'admin' && senha == 'admin123') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TelaAdministrador()),
      );
      return;
    }

    // Normaliza CPF (somente dígitos)
    final cpf = usuarioRaw.replaceAll(RegExp(r'\D'), '');
    if (cpf.length != 11) {
      _mostrarErro('CPF inválido. Digite 11 dígitos.');
      return;
    }
    if (senha.isEmpty) {
      _mostrarErro('Digite a senha.');
      return;
    }

    final url = ApiConfig.uri('/login');

    setState(() => _enviando = true);
    try {
      final response = await http.post(
        url,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'cpf': cpf, 'senha': senha}),
      );

      // Logs úteis
      // ignore: avoid_print
      print('ℹ️ [POST] $url');
      // ignore: avoid_print
      print('ℹ️ Status: ${response.statusCode}');
      // ignore: avoid_print
      print('ℹ️ Resposta: ${response.body}');

      if (response.statusCode == 200) {
        final motorista = jsonDecode(response.body) as Map<String, dynamic>;
        final nome = (motorista['nome'] as String?)?.trim().isNotEmpty == true
            ? motorista['nome'] as String
            : 'Motorista';
        final cpfResp = (motorista['cpf'] as String?) ?? cpf;

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TelaInicioMotorista(
              nomeUsuario: nome,
              cpfMotorista: cpfResp,
            ),
          ),
        );
      } else if (response.statusCode == 401) {
        _mostrarErro('Senha incorreta');
      } else if (response.statusCode == 404) {
        _mostrarErro('Motorista não encontrado');
      } else {
        _mostrarErro('Erro ao fazer login: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      // ignore: avoid_print
      print('❌ SocketException: ${e.message}');
      _mostrarErro(
        'Servidor inacessível. Verifique se o backend está rodando em ${ApiConfig.base} e sem bloqueio de firewall.',
      );
    } catch (e, stack) {
      // ignore: avoid_print
      print('❌ Erro inesperado: $e');
      // ignore: avoid_print
      print(stack);
      _mostrarErro('Erro inesperado ao tentar fazer login.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _usuarioController,
          decoration: InputDecoration(
            labelText: 'CPF',
            prefixIcon: const Icon(Icons.badge),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _senhaController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Senha', 
            prefixIcon: const Icon(Icons.lock),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _enviando ? null : _fazerLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_enviando ? 'Entrando...' : 'Fazer login'),
          ),
        ),
      ],
    );
  }
}

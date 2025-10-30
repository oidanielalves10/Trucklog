import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:trucklog/services/api_config.dart';

class TelaCadastrarUsuario extends StatefulWidget {
  const TelaCadastrarUsuario({super.key});

  @override
  State<TelaCadastrarUsuario> createState() => _TelaCadastrarUsuarioState();
}

class _TelaCadastrarUsuarioState extends State<TelaCadastrarUsuario> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomeController = TextEditingController();
  final TextEditingController cpfController = TextEditingController();
  final TextEditingController telefoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final TextEditingController confirmarSenhaController =
      TextEditingController();

  bool aceitarTermos = false;
  bool enviando = false;

  Future<void> _cadastrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    if (!aceitarTermos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa aceitar os termos.')),
      );
      return;
    }

    final url = ApiConfig.uri('/motorista');

    // Monta o JSON do motorista
    final motorista = {
      'nome': nomeController.text.trim(),
      'cpf': cpfController.text.replaceAll(RegExp(r'\D'), ''),
      'telefone': telefoneController.text.trim(),
      'email': emailController.text.trim().isEmpty
          ? null
          : emailController.text.trim(),
      'senha': senhaController.text.trim(),
    };

    setState(() => enviando = true);

    try {
      final response = await http.post(
        url,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(motorista),
      );

      // Logs para debug
      // ignore: avoid_print
      print('Status: ${response.statusCode}');
      // ignore: avoid_print
      print('Resposta: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cadastro realizado com sucesso!')),
        );
        Navigator.pop(context);
      } else if (response.statusCode == 409) {
        // Conflito (ex.: CPF já cadastrado)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('CPF já cadastrado.')));
      } else if (response.statusCode == 400) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dados inválidos: ${response.body}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao cadastrar: ${response.body}')),
        );
      }
    } catch (e, stackTrace) {
      // ignore: avoid_print
      print('Erro de conexão: $e');
      // ignore: avoid_print
      print('Stack trace: $stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro de conexão. Verifique o backend ou CORS.'),
        ),
      );
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.teal),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    cpfController.dispose();
    telefoneController.dispose();
    emailController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text('Cadastro'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nomeController,
                decoration: _buildInputDecoration(
                  'Nome completo',
                  Icons.person,
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    value!.trim().isEmpty ? 'Digite o nome' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: cpfController,
                decoration: _buildInputDecoration('CPF', Icons.badge),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Digite o CPF';
                  if (value.replaceAll(RegExp(r'\D'), '').length != 11) {
                    return 'CPF inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: telefoneController,
                decoration: _buildInputDecoration('Celular', Icons.phone),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isEmpty ? 'Digite o telefone' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                decoration: _buildInputDecoration('E-mail', Icons.email),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: senhaController,
                decoration: _buildInputDecoration('Senha', Icons.lock),
                obscureText: true,
                validator: (value) => value!.isEmpty ? 'Digite a senha' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmarSenhaController,
                decoration: _buildInputDecoration(
                  'Confirmar senha',
                  Icons.lock_outline,
                ),
                obscureText: true,
                validator: (value) => value != senhaController.text
                    ? 'As senhas não coincidem'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: aceitarTermos,
                    onChanged: (value) =>
                        setState(() => aceitarTermos = value ?? false),
                    activeColor: Colors.teal,
                  ),
                  const Expanded(
                    child: Text(
                      'Declaro que as informações acima são verdadeiras.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: enviando ? null : _cadastrarUsuario,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: Text(
                    enviando ? 'Enviando...' : 'Cadastrar',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:trucklog/services/api_config.dart';

class TelaAlterarSenha extends StatefulWidget {
  const TelaAlterarSenha({super.key});

  @override
  State<TelaAlterarSenha> createState() => _TelaAlterarSenhaState();
}

class _TelaAlterarSenhaState extends State<TelaAlterarSenha> {
  final _formKey = GlobalKey<FormState>();
  final _senhaAtual = TextEditingController();
  final _novaSenha = TextEditingController();
  final _confirma = TextEditingController();

  bool _showAtual = false, _showNova = false, _showConf = false;
  bool _loading = false;

  @override
  void dispose() {
    _senhaAtual.dispose();
    _novaSenha.dispose();
    _confirma.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    try {
      final url = ApiConfig.uri('/auth/change-password'); // ajuste se necessário
      final resp = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'senhaAtual': _senhaAtual.text,
              'novaSenha': _novaSenha.text,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (!mounted) return;

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Senha alterada com sucesso!')),
        );
        Navigator.pop(context);
      } else if (resp.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Senha atual incorreta.')),
        );
      } else {
        String msg = 'Não foi possível alterar a senha.';
        try {
          final j = jsonDecode(resp.body);
          if (j is Map && j['message'] is String) msg = j['message'];
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tempo de conexão esgotado.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro de conexão.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _dec(
    String label, {
    IconData? icon,
    bool show = false,
    VoidCallback? toggle,
  }) {
    final br = BorderRadius.circular(14);
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: Colors.teal) : null,
      suffixIcon: IconButton(
        icon: Icon(show ? Icons.visibility_off : Icons.visibility, color: Colors.grey[700]),
        onPressed: toggle,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: br,
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: br,
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: br,
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: br,
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  Widget _campoSenha({
    required TextEditingController controller,
    required String label,
    required bool obscureFlag,
    required VoidCallback toggle,
    IconData icon = Icons.lock_outline,
    String? Function(String?)? validator,
    void Function(String)? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !obscureFlag,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      decoration: _dec(label, icon: icon, show: obscureFlag, toggle: toggle),
      validator: validator,
      onFieldSubmitted: onSubmitted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        centerTitle: true,
        title: const Text('Alterar Senha', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _campoSenha(
                      controller: _senhaAtual,
                      label: 'Senha atual',
                      obscureFlag: _showAtual,
                      toggle: () => setState(() => _showAtual = !_showAtual),
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe a senha atual' : null,
                    ),
                    const SizedBox(height: 12),
                    _campoSenha(
                      controller: _novaSenha,
                      label: 'Nova senha',
                      obscureFlag: _showNova,
                      toggle: () => setState(() => _showNova = !_showNova),
                      icon: Icons.lock_reset_outlined,
                      // ✅ sem regra de 6+ letras/números — só não vazio
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe a nova senha' : null,
                    ),
                    const SizedBox(height: 12),
                    _campoSenha(
                      controller: _confirma,
                      label: 'Confirmar nova senha',
                      obscureFlag: _showConf,
                      toggle: () => setState(() => _showConf = !_showConf),
                      onSubmitted: (_) => _salvar(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Confirme a nova senha';
                        if (v != _novaSenha.text) return 'As senhas não coincidem';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _salvar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22, width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Salvar nova senha',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Use pelo menos 6 caracteres, misturando letras e números.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

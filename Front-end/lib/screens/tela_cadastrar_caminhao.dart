import 'package:flutter/material.dart';
import 'package:trucklog/models/caminhao.dart';
import 'package:trucklog/repository/caminhao_repository.dart';
import 'package:flutter/services.dart';

class TelaCadastrarCaminhao extends StatefulWidget {
  final CaminhaoRepository caminhaoRepository;
  const TelaCadastrarCaminhao({super.key, required this.caminhaoRepository});

  @override
  State<TelaCadastrarCaminhao> createState() => _TelaCadastrarCaminhaoState();
}

class _TelaCadastrarCaminhaoState extends State<TelaCadastrarCaminhao> {
  final _formKey = GlobalKey<FormState>();
  final cpfController = TextEditingController();
  final placaController = TextEditingController();
  final modeloController = TextEditingController();

  bool enviando = false;
  String? reboqueSelecionado;

  // Mapa enum backend -> nome bonito frontend
  final Map<String, String> nomesBonitosReboque = {
    'CARRETA_LS': 'Carreta LS',
    'CARRETA_4_EIXOS': 'Carreta 4 Eixos',
    'BITREM_7_EIXOS': 'Bitrem 7 Eixos',
    'BITREM_9_EIXOS': 'Bitrem 9 Eixos',
    'RODOTREM_9_EIXOS': 'Rodotrem 9 Eixos',
  };

  @override
  void dispose() {
    cpfController.dispose();
    placaController.dispose();
    modeloController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    final cpfDigits = cpfController.text.replaceAll(RegExp(r'\D'), '');
    if (reboqueSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o tipo de reboque.')),
      );
      return;
    }

    // Normaliza valores antes de enviar
    final novoCaminhao = Caminhao(
      placa: placaController.text.trim().toUpperCase(),
      modelo: modeloController.text.trim(),
      motoristaCpf: cpfDigits,
      tipoReboque: reboqueSelecionado!, // envia o valor exato do enum
    );

    setState(() => enviando = true);
    try {
      await widget.caminhaoRepository.cadastrarCaminhao(novoCaminhao);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Caminhão cadastrado com sucesso!')),
      );

      cpfController.clear();
      placaController.clear();
      modeloController.clear();
      setState(() {
        reboqueSelecionado = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao cadastrar caminhão: $e')),
      );
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text('Cadastrar Caminhão'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Informações do Caminhão',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _campoTexto(
                      controller: cpfController,
                      label: 'CPF do Motorista',
                      tipo: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.isEmpty) return 'Preencha o CPF';
                        if (digits.length != 11) return 'CPF deve ter 11 dígitos';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _campoTexto(
                      controller: placaController,
                      label: 'Placa do Veículo',
                      tipo: TextInputType.text,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [LengthLimitingTextInputFormatter(8)],
                      validator: (v) {
                        final p = (v ?? '').trim().toUpperCase();
                        if (p.isEmpty) return 'Informe a placa';
                        // Aceita padrão antigo (LLLNNNN) e Mercosul (LLLNLNN)
                        if (p.length < 7) return 'Placa inválida';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _campoTexto(
                      controller: modeloController,
                      label: 'Modelo do Caminhão',
                      tipo: TextInputType.text,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe o modelo' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: reboqueSelecionado,
                      decoration: InputDecoration(
                        labelText: 'Tipo de Reboque',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: nomesBonitosReboque.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (valor) => setState(() {
                        reboqueSelecionado = valor;
                      }),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Selecione o tipo de reboque';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: enviando ? null : _cadastrar,
                        icon: const Icon(Icons.check),
                        label: Text(
                          enviando ? 'Enviando...' : 'Cadastrar Caminhão',
                          style: const TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 6,
                        ),
                      ),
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

  Widget _campoTexto({
    required TextEditingController controller,
    required String label,
    required TextInputType tipo,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: tipo,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) return 'Preencha este campo';
            return null;
          },
    );
  }
}

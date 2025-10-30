// tela_cadastrar_carga.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trucklog/models/carga.dart';
import 'package:trucklog/utils/nome_formatado.dart';
import 'package:trucklog/repository/carga_repository.dart';
import 'package:trucklog/repository/caminhao_repository.dart';

class TelaCadastrarCarga extends StatefulWidget {
  const TelaCadastrarCarga({super.key});

  @override
  State<TelaCadastrarCarga> createState() => _TelaCadastrarCargaState();
}

class _TelaCadastrarCargaState extends State<TelaCadastrarCarga> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pesoController = TextEditingController();

  final CaminhaoRepository caminhaoRepository = CaminhaoRepository();

  List<String> placas = [];
  String? placaSelecionada;
  String? tipoCargaSelecionado;

  late final Map<String, String> tiposDeCarga;
  bool carregandoPlacas = false;
  bool enviando = false;

  @override
  void initState() {
    super.initState();
    tiposDeCarga = NomeFormatado.tipoCarga;
    carregarPlacas();
  }

  @override
  void dispose() {
    _pesoController.dispose();
    super.dispose();
  }

  Future<void> carregarPlacas() async {
    setState(() => carregandoPlacas = true);
    try {
      final lista = await caminhaoRepository.listarPlacas();
      if (!mounted) return;
      setState(() {
        placas = lista;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar placas: $e')),
      );
    } finally {
      if (mounted) setState(() => carregandoPlacas = false);
    }
  }

  double _parsePeso(String raw) {
    // Aceita "12.5" ou "12,5"
    final normalized = raw.replaceAll('.', '').replaceAll(',', '.').trim();
    return double.tryParse(normalized) ?? 0.0;
  }

  Future<void> _salvarCarga() async {
    if (!_formKey.currentState!.validate()) return;
    if (placaSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma placa')),
      );
      return;
    }
    if (tipoCargaSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o tipo de carga')),
      );
      return;
    }

    final pesoT = _parsePeso(_pesoController.text);
    if (pesoT <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um peso válido')),
      );
      return;
    }

    try {
      setState(() => enviando = true);

      final int? caminhaoId =
          await caminhaoRepository.buscarIdPorPlaca(placaSelecionada!);

      if (caminhaoId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Caminhão com placa "$placaSelecionada" não encontrado.'),
          ),
        );
        return;
      }

      final descricao = tiposDeCarga[tipoCargaSelecionado!] ?? 'Carga';

      final carga = Carga(
        descricao: descricao,
        peso: pesoT,
        tipoCarga: tipoCargaSelecionado!,
        caminhaoId: caminhaoId,
      );

      final cargaRepository = CargaRepository();
      await cargaRepository.cadastrarCarga(carga);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Carga "$descricao" de ${pesoT.toStringAsFixed(2)} t adicionada ao caminhão $placaSelecionada',
          ),
        ),
      );

      _pesoController.clear();
      setState(() {
        // se cada caminhão só pode ter 1 carga ativa, remove da lista
        placas.remove(placaSelecionada);
        placaSelecionada = null;
        tipoCargaSelecionado = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar carga: $e')),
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
        title: const Text('Cadastrar Carga'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Atualizar placas',
            onPressed: carregandoPlacas ? null : carregarPlacas,
            icon: const Icon(Icons.refresh),
          ),
        ],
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
                      'Informações da Carga',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      decoration: _estiloDropdown('Tipo de Carga'),
                      initialValue: tipoCargaSelecionado,
                      items: tiposDeCarga.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() {
                        tipoCargaSelecionado = value;
                      }),
                      validator: (value) =>
                          value == null ? 'Selecione o tipo de carga' : null,
                    ),
                    const SizedBox(height: 16),
                    _campoTexto(
                      controller: _pesoController,
                      label: 'Peso (t)',
                      tipo: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe o peso';
                        }
                        final p = _parsePeso(v);
                        if (p <= 0) return 'Peso inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: placaSelecionada,
                      decoration: _estiloDropdown('Placa do Caminhão'),
                      items: placas.map((placa) {
                        return DropdownMenuItem<String>(
                          value: placa,
                          child: Text(placa),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() {
                        placaSelecionada = value;
                      }),
                      validator: (value) =>
                          value == null ? 'Selecione uma placa' : null,
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: enviando ? null : _salvarCarga,
                        icon: const Icon(Icons.save),
                        label: Text(
                          enviando ? 'Enviando...' : 'Salvar Carga',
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
                    if (carregandoPlacas) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(minHeight: 4),
                    ],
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: tipo,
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

  InputDecoration _estiloDropdown(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    );
  }
}

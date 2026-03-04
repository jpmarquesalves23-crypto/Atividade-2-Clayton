import 'package:flutter/material.dart';

void main() {
  runApp(const FleetManagerApp());
}

class Veiculo {
  Veiculo({
    required this.modelo,
    required this.valor,
    required this.isAlugado,
  });

  final String modelo;
  final double valor;
  final bool isAlugado;
}

class FleetManagerApp extends StatelessWidget {
  const FleetManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FleetManager 2026',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const FleetManagerPage(),
    );
  }
}

class FleetManagerPage extends StatefulWidget {
  const FleetManagerPage({super.key});

  @override
  State<FleetManagerPage> createState() => _FleetManagerPageState();
}

class _FleetManagerPageState extends State<FleetManagerPage> {
  final TextEditingController _modeloController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();

  final List<Veiculo> _veiculos = <Veiculo>[];
  List<Veiculo> _veiculosExibidos = <Veiculo>[];

  @override
  void dispose() {
    _modeloController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  void _cadastrarVeiculo() {
    final String modelo = _modeloController.text.trim();
    final double? valor = double.tryParse(_valorController.text.replaceAll(',', '.'));

    if (modelo.isEmpty || valor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha modelo e valor válido.')),
      );
      return;
    }

    setState(() {
      _veiculos.add(Veiculo(modelo: modelo, valor: valor, isAlugado: false));
      _veiculosExibidos = List<Veiculo>.from(_veiculos);
    });

    _modeloController.clear();
    _valorController.clear();

    // Uso de forEach: imprime a frota atualizada a cada cadastro.
    _veiculos.forEach((Veiculo v) {
      debugPrint('Frota -> Modelo: ${v.modelo}, Valor: ${v.valor}, Alugado: ${v.isAlugado}');
    });

    // Uso de firstWhere: encontra o primeiro veículo de R$ 50.000.
    final Veiculo encontrado = _veiculos.firstWhere(
      (Veiculo v) => v.valor == 50000,
      orElse: () => Veiculo(modelo: '', valor: 0, isAlugado: false),
    );
    if (encontrado.modelo.isNotEmpty) {
      debugPrint('Veículo encontrado por firstWhere: ${encontrado.modelo}');
    } else {
      debugPrint('Nenhum veículo com valor exato de R\$ 50.000 foi encontrado.');
    }

    // Uso de every: valida se todos os veículos possuem nome.
    final bool todosComNome = _veiculos.every((Veiculo v) => v.modelo.trim().isNotEmpty);
    debugPrint('Validação com every (todos têm nome?): $todosComNome');
  }

  void _filtrarDisponiveis() {
    setState(() {
      _veiculosExibidos = _veiculos.where((Veiculo v) => !v.isAlugado).toList();
    });
  }

  void _ordenarPorPreco() {
    setState(() {
      _veiculosExibidos = List<Veiculo>.from(_veiculosExibidos)
        ..sort((Veiculo a, Veiculo b) => a.valor.compareTo(b.valor));
    });
  }

  double get _valorTotalFrota =>
      _veiculos.fold(0, (double total, Veiculo v) => total + v.valor);

  bool get _temVeiculoAcimaDeCemMil =>
      _veiculos.any((Veiculo v) => v.valor > 100000);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FleetManager 2026')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _modeloController,
              decoration: const InputDecoration(
                labelText: 'Nome do modelo',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valorController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Valor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _cadastrarVeiculo,
              child: const Text('Cadastrar'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                OutlinedButton(
                  onPressed: _filtrarDisponiveis,
                  child: const Text('Ver apenas disponíveis'),
                ),
                OutlinedButton(
                  onPressed: _ordenarPorPreco,
                  child: const Text('Ordenar por Preço'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Valor Total da Frota: R\$ ${_valorTotalFrota.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_temVeiculoAcimaDeCemMil)
                      const Tooltip(
                        message: 'Há veículos acima de R\$ 100.000',
                        child: Text('⚠️', style: TextStyle(fontSize: 22)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _veiculosExibidos.isEmpty
                  ? const Center(child: Text('Nenhum veículo cadastrado.'))
                  : ListView.builder(
                      itemCount: _veiculosExibidos.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Veiculo veiculo = _veiculosExibidos[index];
                        return Card(
                          child: ListTile(
                            title: Text(veiculo.modelo),
                            subtitle: Text(
                              'Valor: R\$ ${veiculo.valor.toStringAsFixed(2)} • '
                              'Disponível: ${!veiculo.isAlugado ? 'Sim' : 'Não'}',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

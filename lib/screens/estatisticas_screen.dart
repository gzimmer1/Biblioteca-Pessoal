import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/estatisticas_service.dart';
import '../services/livro_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/statistic_card.dart';

class EstatisticasScreen extends StatefulWidget {
  const EstatisticasScreen({super.key});

  @override
  State<EstatisticasScreen> createState() => _EstatisticasScreenState();
}

class _EstatisticasScreenState extends State<EstatisticasScreen> {
  late Future<List<Livro>> _future;

  @override
  void initState() {
    super.initState();
    _future = LivroService.instance.carregarLivros();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: SafeArea(
        child: FutureBuilder<List<Livro>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) return Center(child: Text('Erro: ${snapshot.error}'));
            final livros = snapshot.data ?? [];
            if (livros.isEmpty) {
              return const EmptyState(title: 'Ainda não há estatísticas', message: 'Cadastre um livro para visualizar os gráficos.');
            }
            final concluidos = livros.where((livro) => livro.status == StatusLeitura.concluido).length;
            final media = EstatisticasService.mediaAvaliacao(livros);
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(children: [
                  Expanded(child: StatisticCard(label: 'Total', value: '${livros.length}', icon: Icons.menu_book)),
                  const SizedBox(width: 12),
                  Expanded(child: StatisticCard(label: 'Concluídos', value: '$concluidos', icon: Icons.check_circle)),
                ]),
                const SizedBox(height: 12),
                StatisticCard(label: 'Média das avaliações', value: media.toStringAsFixed(1), icon: Icons.star),
                const SizedBox(height: 28),
                Text('Livros por status', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                SizedBox(height: 220, child: PieChart(PieChartData(sectionsSpace: 3, centerSpaceRadius: 35, sections: _statusSections(livros)))),
                const SizedBox(height: 12),
                const Wrap(spacing: 12, runSpacing: 6, children: [
                  _Legend(color: Colors.blue, label: 'Quero ler'),
                  _Legend(color: Colors.orange, label: 'Lendo'),
                  _Legend(color: Colors.green, label: 'Concluído'),
                ]),
                const SizedBox(height: 28),
                Text('Livros concluídos por autor', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                SizedBox(height: 260, child: _BarChart(data: EstatisticasService.porAutor(livros), color: Colors.teal)),
                const SizedBox(height: 28),
                Text('Livros por gênero', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                SizedBox(height: 260, child: _BarChart(data: EstatisticasService.porGenero(livros), color: Theme.of(context).colorScheme.primary)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<PieChartSectionData> _statusSections(List<Livro> livros) {
    final valores = EstatisticasService.porStatus(livros).values.toList();
    final cores = [Colors.blue, Colors.orange, Colors.green];
    return List.generate(valores.length, (index) => PieChartSectionData(value: valores[index].toDouble(), title: '${valores[index]}', color: cores[index], radius: 70));
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.data, required this.color});
  final Map<String, int> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    return BarChart(BarChartData(
      barGroups: entries.asMap().entries.map((entry) => BarChartGroupData(x: entry.key, barRods: [BarChartRodData(toY: entry.value.value.toDouble(), width: 22, color: color)])).toList(),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 48, getTitlesWidget: (value, meta) { final index = value.toInt(); if (index < 0 || index >= entries.length) return const SizedBox.shrink(); return Padding(padding: const EdgeInsets.only(top: 6), child: Text(entries[index].key, style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis)); })),
      ),
    ));
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [CircleAvatar(radius: 6, backgroundColor: color), const SizedBox(width: 5), Text(label)]);
}

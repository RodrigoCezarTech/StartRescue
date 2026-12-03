import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'csv_export.dart';
import 'pdf_export.dart';

class ResultsScreen extends StatelessWidget {
  final SessionForm form;
  final I18n i18n;
  final List<AnswerRow> rows;

  const ResultsScreen({
    super.key,
    required this.form,
    required this.i18n,
    required this.rows,
  });

  Future<void> _exportPdf(BuildContext context) async {
    try {
      final bytes = await buildResultsPdf(form, rows);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'relatorio_startrescue.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar PDF: $e')),
        );
      }
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    try {
      final csvContent = buildCsv(form, rows);
      final bytes = utf8.encode('\uFEFF$csvContent');
      await Share.shareXFiles(
        [
          XFile.fromData(
            bytes,
            mimeType: 'text/csv',
            name: 'relatorio_startrescue.csv',
          ),
        ],
        fileNameOverrides: ['relatorio_startrescue.csv'],
        text: 'Dados do relatório StartRescue',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar CSV: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final correct = rows.where((r) => r.sua == r.correta).length;
    final percent = rows.isEmpty ? 0 : (correct / rows.length * 100).round();

    final errors = rows.length - correct;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(i18n.result)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF101E35), Color(0xFF23335B)]),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.analytics_outlined, color: Color(0xFF67E8F9), size: 32),
                      const SizedBox(height: 12),
                      Text(i18n.t('Triagem concluída', 'Triage complete', 'Triaje completado'),
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 148, height: 148,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(child: CircularProgressIndicator(
                              value: rows.isEmpty ? 0.0 : correct / rows.length,
                              strokeWidth: 10,
                              backgroundColor: const Color(0xFF334155),
                              color: const Color(0xFF67E8F9),
                            )),
                            Column(mainAxisSize: MainAxisSize.min, children: [
                              Text('$percent%', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                              Text(i18n.t('Precisão', 'Accuracy', 'Precisión'), style: const TextStyle(color: Color(0xFFCBD5E1))),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, constraints) {
                  final cards = [
                    _metric(context, i18n.t('Casos', 'Cases', 'Casos'), rows.length, Icons.assignment_outlined, const Color(0xFF38BDF8)),
                    _metric(context, i18n.t('Acertos', 'Correct', 'Aciertos'), correct, Icons.check_circle_outline, const Color(0xFF22C55E)),
                    _metric(context, i18n.t('Erros', 'Errors', 'Errores'), errors, Icons.error_outline, const Color(0xFFF87171)),
                  ];
                  return Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final card in cards)
                      SizedBox(width: constraints.maxWidth >= 450 ? (constraints.maxWidth - 20) / 3 : constraints.maxWidth, child: card),
                  ]);
                }),
                const SizedBox(height: 24),
                Text(i18n.t('Desempenho por prioridade', 'Performance by priority', 'Rendimiento por prioridad'), style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final priority in TriageColor.values)
                  _priority(context, priority),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _exportPdf(context),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(i18n.exportPdf),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _exportCsv(context),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: Text(i18n.exportCsv),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                ),
                const SizedBox(height: 12),
                TextButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), child: Text(i18n.backHome)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, int value, IconData icon, Color color) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text('$value', style: Theme.of(context).textTheme.headlineMedium),
          Text(label),
        ]),
      ),
    );
  }

  Widget _priority(BuildContext context, TriageColor priority) {
    final cases = rows.where((r) => r.correta == priority).toList();
    final correct = cases.where((r) => r.sua == r.correta).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: priority.color(), shape: BoxShape.circle, border: Border.all(color: Colors.grey))),
            const SizedBox(width: 10),
            Expanded(child: Text(priority.label(i18n.lang))),
            Text('$correct / ${cases.length}'),
          ]),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: cases.isEmpty ? 0.0 : correct / cases.length,
            color: priority == TriageColor.black ? Colors.grey : priority.color(),
            borderRadius: BorderRadius.circular(6),
          ),
        ]),
      ),
    );
  }
}

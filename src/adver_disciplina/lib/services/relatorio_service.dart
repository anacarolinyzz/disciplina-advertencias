
import 'package:flutter/services.dart';
import 'package:adver/models/aluno.dart';
import 'package:adver/models/advertencia.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class RelatorioService {
  RelatorioService._();

  // Carrega somente o símbolo do IFPI.
  static Future<pw.MemoryImage> _carregarLogo() async {
    final imagem = await rootBundle.load(
      'assets/images/logo_ifpi.png',
    );

    return pw.MemoryImage(
      imagem.buffer.asUint8List(),
    );
  }

  // RELATÓRIOS GERAIS

static Future<void> gerarPdf({
  required List<Advertencia> advertencias,
  required Map<String, Aluno> alunosPorMatricula,
  required Map<String, int> contagemPorAluno,
  required String tipoRelatorio,
  required String cursoSelecionado,
  required String turmaSelecionada,
  required int quantidadeMinima,
  required String periodo,
  required String Function(DateTime) formatarData,
}) async {
  final pdf = pw.Document();
  final dataEmissao = formatarData(DateTime.now());
  final logo = await _carregarLogo();

  String titulo = 'Relatório por $tipoRelatorio';

  if (tipoRelatorio == 'Quantidade') {
    titulo += ' de advertências';
  }

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),

      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Image(
            logo,
            width: 55,
            height: 55,
            fit: pw.BoxFit.contain,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            titulo,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Divider(),
        ],
      ),

      build: (context) => [
        pw.Text('Data de emissão: $dataEmissao'),
        pw.SizedBox(height: 5),
        pw.Text('Período: $periodo'),
        pw.Text('Curso: $cursoSelecionado'),
        pw.Text('Turma: $turmaSelecionada'),

        if (tipoRelatorio == 'Quantidade')
          pw.Text('Quantidade mínima: $quantidadeMinima'),

        pw.SizedBox(height: 15),

        pw.Text(
          'Total de advertências: ${advertencias.length}',
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(height: 12),

        pw.TableHelper.fromTextArray(
          headers: [
            'Data',
            'Aluno',
            'Curso',
            'Turma',
            'Justificativa',
            'Qtd.',
          ],

          data: advertencias.map((advertencia) {
            final aluno =
                alunosPorMatricula[advertencia.matriculaAluno];

            final quantidade =
                contagemPorAluno[advertencia.matriculaAluno] ?? 0;

            return [
              formatarData(advertencia.data),
              aluno?.nome ?? 'Aluno não encontrado',
              aluno?.curso ?? '-',
              aluno?.turma ?? '-',
              advertencia.justificativa,
              quantidade.toString(),
            ];
          }).toList(),

          // Distribuição das larguras das colunas.
          columnWidths: {
            0: const pw.FlexColumnWidth(1.5),
            1: const pw.FlexColumnWidth(2.2),
            2: const pw.FlexColumnWidth(1.8),
            3: const pw.FlexColumnWidth(1.5),
            4: const pw.FlexColumnWidth(3.5),
            5: const pw.FlexColumnWidth(0.8),
          },

          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 8,
          ),

          cellStyle: const pw.TextStyle(
            fontSize: 8,
            lineSpacing: 2,
          ),

          headerDecoration: const pw.BoxDecoration(
            color: PdfColors.grey300,
          ),

          cellAlignment: pw.Alignment.topLeft,

          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 8,
          ),

          border: pw.TableBorder.all(
            color: PdfColors.grey400,
            width: 0.5,
          ),
        ),
      ],
    ),
  );

  await Printing.layoutPdf(
    onLayout: (format) async => pdf.save(),
    format: PdfPageFormat.a4,
  );
}


  // RELATÓRIO INDIVIDUAL POR ALUNO
  
static Future<void> gerarPdfAluno({
  required Aluno aluno,
  required List<Map<String, dynamic>> historico,
}) async {
  final pdf = pw.Document();
  final logo = await _carregarLogo();

  final agora = DateTime.now();

  final dataEmissao =
      '${agora.day.toString().padLeft(2, '0')}/'
      '${agora.month.toString().padLeft(2, '0')}/'
      '${agora.year}';

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),

      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Image(
            logo,
            width: 55,
            height: 55,
            fit: pw.BoxFit.contain,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Relatório individual do aluno',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Divider(),
        ],
      ),

      build: (context) => [
        pw.Text('Data de emissão: $dataEmissao'),
        pw.SizedBox(height: 15),

        pw.Text(
          'Dados do aluno',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(height: 8),

        pw.Text('Nome: ${aluno.nome}'),
        pw.Text('Matrícula: ${aluno.matricula}'),
        pw.Text('Curso: ${aluno.curso}'),
        pw.Text('Turma: ${aluno.turma}'),

        pw.SizedBox(height: 15),

        pw.Text(
          'Total de registros: ${historico.length}',
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(height: 12),

        if (historico.isEmpty)
          pw.Center(
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Text(
                'Nenhuma advertência encontrada para este aluno.',
              ),
            ),
          )
        else
          pw.TableHelper.fromTextArray(
            headers: [
              'Data',
              'Tipo de medida',
              'Justificativa legal',
              'Descrição',
            ],

            data: historico.map((advertencia) {
              return [
                _formatarDataHistorico(
                  advertencia['data_advertencia'],
                ),
                advertencia['tipoMedida']?.toString() ??
                    'Não identificado',
                advertencia['justificativaLegal']?.toString() ??
                    '-',
                advertencia['descricao']?.toString() ?? '-',
              ];
            }).toList(),

            // Largura proporcional das colunas.
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(1.8),
              2: const pw.FlexColumnWidth(3.5),
              3: const pw.FlexColumnWidth(3.5),
            },

            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),

            cellStyle: const pw.TextStyle(
              fontSize: 9,
              lineSpacing: 3,
            ),

            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.grey300,
            ),

            cellAlignment: pw.Alignment.topLeft,

            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 10,
            ),

            border: pw.TableBorder.all(
              color: PdfColors.grey400,
              width: 0.5,
            ),
          ),
      ],
    ),
  );

  await Printing.layoutPdf(
  onLayout: (format) async => pdf.save(),
  format: PdfPageFormat.a4,
);
}


  // FORMATAR DATA DO HISTÓRICO
  static String _formatarDataHistorico(dynamic valor) {
    if (valor == null) return '-';

    String data = valor.toString();

    if (data.contains('T')) {
      data = data.split('T').first;
    }

    final partes = data.split('-');

    if (partes.length == 3) {
      return '${partes[2]}/${partes[1]}/${partes[0]}';
    }

    return data;
  }
}

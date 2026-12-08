
import 'package:flutter/material.dart';

class SelecaoTipoRelatorio extends StatelessWidget {
  final String valor;
  final ValueChanged<String> aoAlterar;

  const SelecaoTipoRelatorio({
    super.key,
    required this.valor,
    required this.aoAlterar,
  });

  @override
  Widget build(BuildContext context) {
    final opcoes = <String, String>{
      'Turma': 'Por turma',
      'Curso': 'Por curso',
      'Quantidade': 'Por quantidade de advertências',
      'Data': 'Por data',
      'Aluno': 'Por aluno',
    };

    return DropdownButtonFormField<String>(
      value: valor,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Tipo de relatório',
        border: OutlineInputBorder(),
      ),
      items: opcoes.entries.map((opcao) {
        return DropdownMenuItem<String>(
          value: opcao.key,
          child: Text(opcao.value),
        );
      }).toList(),
      onChanged: (novoValor) {
        if (novoValor != null) {
          aoAlterar(novoValor);
        }
      },
    );
  }
}

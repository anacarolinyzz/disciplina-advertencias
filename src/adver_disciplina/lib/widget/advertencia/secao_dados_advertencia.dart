
import 'package:flutter/material.dart';

class SecaoDadosAdvertencia extends StatelessWidget {
  final bool emLote;
  final TextEditingController dataController;
  final TextEditingController descricaoController;

  final String? tipoSelecionado;
  final ValueChanged<String?> onTipoChanged;

  final String? justificativaSelecionada;
  final List<String> justificativas;
  final ValueChanged<String?> onJustificativaChanged;

  final String curso;
  final String turma;
  final String matricula;

  const SecaoDadosAdvertencia({
    super.key,
    required this.emLote,
    required this.dataController,
    required this.descricaoController,
    required this.tipoSelecionado,
    required this.onTipoChanged,
    required this.justificativaSelecionada,
    required this.justificativas,
    required this.onJustificativaChanged,
    required this.curso,
    required this.turma,
    required this.matricula,
  });

  static const List<String> tiposAdvertencia = [
    'Advertência oral',
    'Advertência por escrito',
    'Suspensão',
  ];

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (dataEscolhida != null) {
      final dia = dataEscolhida.day.toString().padLeft(2, '0');
      final mes = dataEscolhida.month.toString().padLeft(2, '0');
      final ano = dataEscolhida.year;

      dataController.text = '$dia/$mes/$ano';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informações da ocorrência',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Tipo de medida disciplinar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: tiposAdvertencia.map((tipo) {
                final selecionado = tipoSelecionado == tipo;

                return ChoiceChip(
                  label: Text(tipo),
                  selected: selecionado,
                  onSelected: (_) => onTipoChanged(tipo),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            if (isMobile) ...[
              _buildCampoData(context),
              const SizedBox(height: 16),
              _buildCampoJustificativa(),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildCampoData(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCampoJustificativa(),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            const Text(
              'Descrição da ocorrência',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: descricaoController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Descreva os detalhes da ocorrência...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isMobile) ...[
              _buildInfoBox(
                context,
                'Curso',
                emLote ? 'Múltiplos' : curso,
              ),
              const SizedBox(height: 8),
              _buildInfoBox(
                context,
                'Ano/Período Letivo',
                emLote ? 'Múltiplos' : turma,
              ),
              const SizedBox(height: 8),
              _buildInfoBox(
                context,
                'Matrícula',
                emLote ? 'Múltiplas' : matricula,
              ),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildInfoBox(
                      context,
                      'Curso',
                      emLote ? 'Múltiplos' : curso,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoBox(
                      context,
                      'Ano/Período Letivo',
                      emLote ? 'Múltiplos' : turma,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoBox(
                      context,
                      'Matrícula',
                      emLote ? 'Múltiplas' : matricula,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCampoData(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Data da ocorrência',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: dataController,
          readOnly: true,
          onTap: () => _selecionarData(context),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selecionarData(context),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

 Widget _buildCampoJustificativa() {
  return _CampoJustificativa(
    tipoSelecionado: tipoSelecionado,
    justificativas: justificativas,
    justificativaSelecionada: justificativaSelecionada,
    onJustificativaChanged: onJustificativaChanged,
    textoParaExibicao: _textoParaExibicao,
  );
}

  Widget _buildInfoBox(
    BuildContext context,
    String label,
    String value,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[800] : Colors.grey[300],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }

  String _textoParaExibicao(String justificativa) {
    return justificativa.replaceFirst(
      RegExp(
        r'^Organização Didática do IFPI, Art\. 160, inciso [IV]+, alínea ',
      ),
      '',
    );
  }
}

class _CampoJustificativa extends StatefulWidget {
  final List<String> justificativas;
  final String? justificativaSelecionada;
  final ValueChanged<String?> onJustificativaChanged;
  final String Function(String) textoParaExibicao;
  final String? tipoSelecionado;

  const _CampoJustificativa({
    required this.justificativas,
    required this.justificativaSelecionada,
    required this.onJustificativaChanged,
    required this.textoParaExibicao,
    required this.tipoSelecionado,
  });

  @override
  State<_CampoJustificativa> createState() =>
      _CampoJustificativaState();
}

class _CampoJustificativaState extends State<_CampoJustificativa> {
  bool _modoPesquisa = false;

  String _normalizarTexto(String texto) {
    const acentuados = 'áàãâäéèêëíìîïóòõôöúùûüç';
    const semAcentos = 'aaaaaeeeeiiiiooooouuuuc';

    texto = texto.toLowerCase();

    for (int i = 0; i < acentuados.length; i++) {
      texto = texto.replaceAll(
        acentuados[i],
        semAcentos[i],
      );
    }

    return texto.trim();
  }

  @override
  Widget build(BuildContext context) {
    final bool tipoFoiSelecionado =
    widget.tipoSelecionado != null &&
    widget.tipoSelecionado!.isNotEmpty;
    final tema = Theme.of(context);
    final isDark = tema.brightness == Brightness.dark;

    return Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      'Justificativa Legal',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),

    const SizedBox(height: 8),

    if (!tipoFoiSelecionado)
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Selecione primeiro o tipo de medida disciplinar.',
              ),
            ),
          ],
        ),
      )
    else ...[
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Selecionar'),
            avatar: const Icon(Icons.arrow_drop_down, size: 18),
            selected: !_modoPesquisa,
            onSelected: (_) {
              setState(() => _modoPesquisa = false);
            },
          ),
          ChoiceChip(
            label: const Text('Pesquisar'),
            avatar: const Icon(Icons.search, size: 18),
            selected: _modoPesquisa,
            onSelected: (_) {
              setState(() => _modoPesquisa = true);
            },
          ),
        ],
      ),

      const SizedBox(height: 8),

      if (!_modoPesquisa)
        DropdownButtonFormField<String>(
          initialValue: widget.justificativas.contains(
            widget.justificativaSelecionada,
          )
              ? widget.justificativaSelecionada
              : null,
          hint: const Text('Selecione a alínea...'),
          isExpanded: true,
          items: widget.justificativas.asMap().entries.map((entry) {
            final index = entry.key;
            final justificativa = entry.value;

            return DropdownMenuItem<String>(
              value: justificativa,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                color: index.isEven
                    ? (isDark ? Colors.grey.shade800 : Colors.white)
                    : (isDark
                        ? Colors.grey.shade900
                        : Colors.grey.shade200),
                child: Text(
                  widget.textoParaExibicao(justificativa),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tema.colorScheme.onSurface,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
          selectedItemBuilder: (context) {
            return widget.justificativas.map((justificativa) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.textoParaExibicao(justificativa),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tema.colorScheme.onSurface,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList();
          },
          onChanged: widget.onJustificativaChanged,
          decoration: InputDecoration(
            hintText: 'Selecione a alínea...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        )
      else
        Autocomplete<String>(
          key: ValueKey(widget.justificativaSelecionada),
          displayStringForOption: (option) =>
              widget.textoParaExibicao(option),
          optionsBuilder: (TextEditingValue value) {
            final pesquisa = _normalizarTexto(value.text);

            if (pesquisa.isEmpty) {
              return const Iterable<String>.empty();
            }

            return widget.justificativas.where((justificativa) {
              return _normalizarTexto(justificativa)
                  .contains(pesquisa);
            });
          },
          onSelected: widget.onJustificativaChanged,
          fieldViewBuilder: (
            context,
            controller,
            focusNode,
            onEditingComplete,
          ) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              onEditingComplete: onEditingComplete,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Digite uma palavra, como celular...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          controller.clear();
                          focusNode.requestFocus();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          },
          optionsViewBuilder: (
            context,
            onSelected,
            options,
          ) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 8,
                color: tema.cardColor,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    border: Border.all(color: tema.dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final justificativa = options.elementAt(index);

                      return ListTile(
                        title: Text(
                          widget.textoParaExibicao(justificativa),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () => onSelected(justificativa),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
    ],
  ],
);
  }
}

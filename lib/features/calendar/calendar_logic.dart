import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MeuCalendarioApp());

class MeuCalendarioApp extends StatelessWidget {
  const MeuCalendarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Calendário',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const CalendarioPage(),
    );
  }
}

/// ---------------------------------------------------------------------------
/// MODELO
/// ---------------------------------------------------------------------------
class DiaEntrada {
  final String nota;
  final int? cor; // valor ARGB (Color.value) ou null se não houver cor

  const DiaEntrada({this.nota = '', this.cor});

  bool get estaVazio => nota.trim().isEmpty && cor == null;
  bool get temNota => nota.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {'nota': nota, 'cor': cor};

  factory DiaEntrada.fromJson(Map<String, dynamic> json) => DiaEntrada(
        nota: (json['nota'] as String?) ?? '',
        cor: json['cor'] as int?,
      );
}

/// ---------------------------------------------------------------------------
/// ARMAZENAMENTO LOCAL (shared_preferences)
/// ---------------------------------------------------------------------------
class CalendarioStorage {
  static const _chave = 'calendario_entradas_v1';

  static Future<Map<String, DiaEntrada>> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chave);
    if (texto == null) return {};
    try {
      final mapa = jsonDecode(texto) as Map<String, dynamic>;
      return mapa.map(
        (k, v) => MapEntry(k, DiaEntrada.fromJson(v as Map<String, dynamic>)),
      );
    } catch (_) {
      return {};
    }
  }

  static Future<void> salvar(Map<String, DiaEntrada> dados) async {
    final prefs = await SharedPreferences.getInstance();
    final mapa = dados.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_chave, jsonEncode(mapa));
  }
}

/// ---------------------------------------------------------------------------
/// TELA PRINCIPAL
/// ---------------------------------------------------------------------------
class CalendarioPage extends StatefulWidget {
  const CalendarioPage({super.key});

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  static const _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];
  static const _diasSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  late DateTime _mesAtual;
  Map<String, DiaEntrada> _entradas = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _mesAtual = DateTime(hoje.year, hoje.month);
    _carregar();
  }

  Future<void> _carregar() async {
    final dados = await CalendarioStorage.carregar();
    if (!mounted) return;
    setState(() {
      _entradas = dados;
      _carregando = false;
    });
  }

  String _chave(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool _mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _mudarMes(int delta) {
    setState(() {
      _mesAtual = DateTime(_mesAtual.year, _mesAtual.month + delta);
    });
  }

  void _irParaHoje() {
    final hoje = DateTime.now();
    setState(() => _mesAtual = DateTime(hoje.year, hoje.month));
  }

  Future<void> _abrirEditor(DateTime data) async {
    final chave = _chave(data);
    final atual = _entradas[chave];

    final resultado = await showModalBottomSheet<_ResultadoEditor>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditorDia(data: data, entrada: atual),
    );

    if (resultado == null) return; // fechou sem salvar

    setState(() {
      if (resultado.entrada == null || resultado.entrada!.estaVazio) {
        _entradas.remove(chave);
      } else {
        _entradas[chave] = resultado.entrada!;
      }
    });
    await CalendarioStorage.salvar(_entradas);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Calendário'),
        actions: [
          IconButton(
            tooltip: 'Ir para hoje',
            icon: const Icon(Icons.today),
            onPressed: _irParaHoje,
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Cabeçalho do mês
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => _mudarMes(-1),
                      ),
                      Text(
                        '${_meses[_mesAtual.month - 1]} ${_mesAtual.year}',
                        style: tema.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => _mudarMes(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Dias da semana
                  Row(
                    children: _diasSemana
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: tema.textTheme.labelLarge?.copyWith(
                                    color: tema.colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),

                  // Grade dos dias
                  Expanded(child: _buildGrade(tema)),
                ],
              ),
            ),
    );
  }

  Widget _buildGrade(ThemeData tema) {
    final primeiroDia = DateTime(_mesAtual.year, _mesAtual.month, 1);
    final totalDias = DateTime(_mesAtual.year, _mesAtual.month + 1, 0).day;
    final deslocamento = primeiroDia.weekday % 7; // domingo = 0
    final totalCelulas = deslocamento + totalDias;
    final hoje = DateTime.now();

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemCount: totalCelulas,
      itemBuilder: (context, index) {
        if (index < deslocamento) return const SizedBox.shrink();

        final dia = index - deslocamento + 1;
        final data = DateTime(_mesAtual.year, _mesAtual.month, dia);
        final entrada = _entradas[_chave(data)];
        final ehHoje = _mesmoDia(data, hoje);

        final corFundo = entrada?.cor != null ? Color(entrada!.cor!) : null;
        final corTexto = corFundo == null
            ? tema.colorScheme.onSurface
            : (ThemeData.estimateBrightnessForColor(corFundo) ==
                    Brightness.dark
                ? Colors.white
                : Colors.black87);

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _abrirEditor(data),
          child: Container(
            decoration: BoxDecoration(
              color: corFundo ?? tema.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
              border: ehHoje
                  ? Border.all(color: tema.colorScheme.primary, width: 2.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$dia',
                  style: TextStyle(
                    color: corTexto,
                    fontWeight: ehHoje ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                // Marcador de "tem anotação"
                if (entrada?.temNota ?? false)
                  Positioned(
                    bottom: 5,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: corFundo == null
                            ? tema.colorScheme.primary
                            : corTexto,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------------
/// EDITOR (BOTTOM SHEET)
/// ---------------------------------------------------------------------------
class _ResultadoEditor {
  final DiaEntrada? entrada; // null = remover
  const _ResultadoEditor(this.entrada);
}

class _EditorDia extends StatefulWidget {
  final DateTime data;
  final DiaEntrada? entrada;

  const _EditorDia({required this.data, this.entrada});

  @override
  State<_EditorDia> createState() => _EditorDiaState();
}

class _EditorDiaState extends State<_EditorDia> {
  static const _paleta = <Color>[
    Color(0xFFE53935), // vermelho
    Color(0xFFFB8C00), // laranja
    Color(0xFFFDD835), // amarelo
    Color(0xFF43A047), // verde
    Color(0xFF00ACC1), // ciano
    Color(0xFF1E88E5), // azul
    Color(0xFF8E24AA), // roxo
    Color(0xFFD81B60), // rosa
    Color(0xFF6D4C41), // marrom
    Color(0xFF757575), // cinza
  ];

  late final TextEditingController _controller;
  int? _corSelecionada;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.entrada?.nota ?? '');
    _corSelecionada = widget.entrada?.cor;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _titulo {
    final d = widget.data;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  void _salvar() {
    final entrada = DiaEntrada(
      nota: _controller.text.trim(),
      cor: _corSelecionada,
    );
    Navigator.pop(context, _ResultadoEditor(entrada));
  }

  void _apagar() {
    Navigator.pop(context, const _ResultadoEditor(null));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teclado = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + teclado),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titulo,
              style: tema.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 5,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Anotação',
                hintText: 'Escreva algo sobre este dia...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Cor do dia (opcional)', style: tema.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                // Opção "sem cor"
                _BolinhaCor(
                  cor: null,
                  selecionada: _corSelecionada == null,
                  onTap: () => setState(() => _corSelecionada = null),
                ),
                for (final c in _paleta)
                  _BolinhaCor(
                    cor: c,
                    selecionada: _corSelecionada == c.toARGB32(),
                    onTap: () => setState(() => _corSelecionada = c.toARGB32()),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.entrada != null)
                  TextButton.icon(
                    onPressed: _apagar,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Limpar'),
                    style: TextButton.styleFrom(
                      foregroundColor: tema.colorScheme.error,
                    ),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _salvar,
                  child: const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BolinhaCor extends StatelessWidget {
  final Color? cor; // null = sem cor
  final bool selecionada;
  final VoidCallback onTap;

  const _BolinhaCor({
    required this.cor,
    required this.selecionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: cor ?? Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: selecionada
                ? tema.colorScheme.primary
                : tema.colorScheme.outline,
            width: selecionada ? 3 : 1,
          ),
        ),
        child: cor == null
            ? Icon(Icons.format_color_reset,
                size: 20, color: tema.colorScheme.outline)
            : (selecionada
                ? Icon(
                    Icons.check,
                    size: 20,
                    color: ThemeData.estimateBrightnessForColor(cor!) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black87,
                  )
                : null),
      ),
    );
  }
}

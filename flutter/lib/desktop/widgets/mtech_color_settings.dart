import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_colors.dart';
import 'package:flutter_hbb/common/mtech_palettes.dart';
import 'package:get/get.dart';

/// Cartao "Cores do aplicativo" das configuracoes: Original, Cores da M-Tech,
/// Personalizada (grade de cores + codigo hexadecimal) e botao de resetar.
class MtechColorSettings extends StatefulWidget {
  const MtechColorSettings({Key? key}) : super(key: key);

  @override
  State<MtechColorSettings> createState() => _MtechColorSettingsState();
}

class _Swatch {
  final String name;
  final Color color;
  const _Swatch(this.name, this.color);
}

const List<_Swatch> _swatches = [
  _Swatch('Azul-marinho M-Tech', Color(0xFF1E3A6E)),
  _Swatch('Vermelho M-Tech', Color(0xFFED1C24)),
  _Swatch('Preto M-Tech', Color(0xFF231F20)),
  _Swatch('Azul', Color(0xFF0071FF)),
  _Swatch('Azul claro', Color(0xFF2C8CFF)),
  _Swatch('Ciano', Color(0xFF00B6F0)),
  _Swatch('Verde-água', Color(0xFF00A99D)),
  _Swatch('Verde', Color(0xFF2E9E5B)),
  _Swatch('Amarelo', Color(0xFFF2B705)),
  _Swatch('Laranja', Color(0xFFF57C00)),
  _Swatch('Vermelho', Color(0xFFD32F2F)),
  _Swatch('Rosa', Color(0xFFD81B60)),
  _Swatch('Roxo', Color(0xFF6A4C93)),
  _Swatch('Cinza', Color(0xFF607D8B)),
];

class _MtechColorSettingsState extends State<MtechColorSettings> {
  late String _mode;
  late Color _primary;
  late Color _accent;
  final _primaryHex = TextEditingController();
  final _accentHex = TextEditingController();
  String _error = '';

  @override
  void initState() {
    super.initState();
    _mode = MtechColors.mode;
    _primary = MtechColors.primaryOverride ?? MyTheme.accent;
    _accent = MtechColors.accentOverride ?? MyTheme.accent;
    _primaryHex.text = MtechColors.toHex(_primary);
    _accentHex.text = MtechColors.toHex(_accent);
  }

  @override
  void dispose() {
    _primaryHex.dispose();
    _accentHex.dispose();
    super.dispose();
  }

  Future<void> _choose(String m) async {
    if (m == 'original') {
      await MtechColors.reset();
    } else if (m == 'mtech') {
      await MtechColors.setMode('mtech');
    } else {
      await MtechColors.setCustom(_primary, _accent);
    }
    setState(() {
      _mode = m;
      _error = '';
    });
    await MtechColors.reload();
  }

  Future<void> _applyPreset(MtechPalette p) async {
    await MtechColors.setBackground(p.id);
    await MtechColors.setCustom(p.primary, p.accent);
    setState(() {
      _mode = 'custom';
      _primary = p.primary;
      _accent = p.accent;
      _primaryHex.text = MtechColors.toHex(p.primary);
      _accentHex.text = MtechColors.toHex(p.accent);
    });
    await MtechColors.reload();
  }

  Future<void> _applyBg(String id) async {
    await MtechColors.setBackground(id);
    setState(() {});
    await MtechColors.reload();
  }

  Widget _gradDot(List<Color> colors, bool selected, String tip,
      VoidCallback onTap) {
    return Tooltip(
      message: tip,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors),
            border: Border.all(
                color: selected ? Colors.white : Colors.white24,
                width: selected ? 3 : 1),
          ),
          child: selected
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
      ),
    );
  }

  Widget _presetsSection() {
    final bg = MtechColors.backgroundId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text('Temas prontos',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: MtechPalettes.all
              .map((p) => _gradDot([p.primary, p.accent], bg == p.id && _mode == 'custom',
                  p.name, () => _applyPreset(p)))
              .toList(),
        ),
        const SizedBox(height: 16),
        const Text('Fundo do aplicativo',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _gradDot(const [Color(0xFF0A1024), Color(0xFF1A1142)], bg.isEmpty,
                'Padrão', () => _applyBg('')),
            ...MtechPalettes.all.map((p) => _gradDot(
                [p.dark[0], p.dark[2]], bg == p.id, p.name, () => _applyBg(p.id))),
          ],
        ),
      ],
    );
  }

  Future<void> _applyCustom() async {
    await MtechColors.setCustom(_primary, _accent);
    setState(() => _mode = 'custom');
    await MtechColors.reload();
  }

  void _pick(bool primary, Color c) {
    setState(() {
      if (primary) {
        _primary = c;
        _primaryHex.text = MtechColors.toHex(c);
      } else {
        _accent = c;
        _accentHex.text = MtechColors.toHex(c);
      }
      _error = '';
    });
    _applyCustom();
  }

  void _applyHex(bool primary) {
    final c =
        MtechColors.parse(primary ? _primaryHex.text : _accentHex.text);
    if (c == null) {
      setState(() => _error = 'Código inválido. Use o formato #RRGGBB.');
      return;
    }
    _pick(primary, c);
  }

  Widget _swatchRow(String title, bool primary) {
    final current = primary ? _primary : _accent;
    final hex = primary ? _primaryHex : _accentHex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _swatches.map((s) {
            final selected = s.color.value == current.value;
            return Tooltip(
              message: s.name,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _pick(primary, s.color),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: s.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: selected ? Colors.white : Colors.white24,
                        width: selected ? 3 : 1),
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: TextField(
                controller: hex,
                maxLength: 7,
                decoration: const InputDecoration(
                    hintText: '#RRGGBB', counterText: '', isDense: true),
                onSubmitted: (_) => _applyHex(primary),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
                onPressed: () => _applyHex(primary),
                child: const Text('Aplicar')),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, String value) => ChoiceChip(
          label: Text(label),
          selected: _mode == value,
          onSelected: (_) => _choose(value),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip('Original', 'original'),
            chip('Cores da M-Tech', 'mtech'),
            chip('Personalizada', 'custom'),
          ],
        ),
        _presetsSection(),
        if (_mode == 'custom') ...[
          const SizedBox(height: 16),
          _swatchRow('Cor principal (botões)', true),
          const SizedBox(height: 16),
          _swatchRow('Cor de destaque (barras e marcas)', false),
        ],
        if (_error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error,
                style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
          ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _mode == 'original' ? null : () => _choose('original'),
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Resetar para o original'),
        ),
      ],
    ).paddingSymmetric(vertical: 4);
  }
}

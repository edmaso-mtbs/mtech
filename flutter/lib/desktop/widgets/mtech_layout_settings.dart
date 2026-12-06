import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_layout.dart';

/// Cartao "Tamanho e layout" das configuracoes.
class MtechLayoutSettings extends StatefulWidget {
  const MtechLayoutSettings({Key? key}) : super(key: key);

  @override
  State<MtechLayoutSettings> createState() => _MtechLayoutSettingsState();
}

class _MtechLayoutSettingsState extends State<MtechLayoutSettings> {
  late bool _edit;
  late double _zoom;

  @override
  void initState() {
    super.initState();
    _edit = MtechLayout.editEnabled;
    _zoom = MtechLayout.zoomPercent.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ajustar o layout manualmente'),
          subtitle: const Text(
              'Mostra um divisor que você arrasta para mudar a largura da barra lateral.',
              style: TextStyle(fontSize: 12)),
          value: _edit,
          onChanged: (v) async {
            await MtechLayout.setEditEnabled(v);
            setState(() => _edit = v);
            await reloadAllWindows();
          },
        ),
        const SizedBox(height: 8),
        Text('Tamanho da interface: ${_zoom.round()}%',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        Slider(
          value: _zoom,
          min: 100,
          max: 150,
          divisions: 10,
          label: '${_zoom.round()}%',
          onChanged: (v) => setState(() => _zoom = v),
          onChangeEnd: (v) async {
            await MtechLayout.setZoomPercent(v.round());
            await reloadAllWindows();
          },
        ),
        const Text(
            'Amplia a interface inteira (botões, textos e cartões). A janela pode ser redimensionada arrastando as bordas.',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () async {
            await MtechLayout.reset();
            setState(() {
              _edit = false;
              _zoom = 100;
            });
            await reloadAllWindows();
          },
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Restaurar layout padrão'),
        ),
      ],
    );
  }
}

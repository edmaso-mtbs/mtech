import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';

/// Parte direita da barra do topo: estado do servico e botao de tema.
class MtechTitleTail extends StatefulWidget {
  const MtechTitleTail({Key? key}) : super(key: key);

  @override
  State<MtechTitleTail> createState() => _MtechTitleTailState();
}

class _MtechTitleTailState extends State<MtechTitleTail> {
  Widget _status() {
    return Obx(() {
      final s = stateGlobal.svcStatus.value;
      final ready = s == SvcStatus.ready;
      final connecting = s == SvcStatus.connecting;
      final label = ready
          ? 'Pronto para conectar'
          : (connecting ? 'Conectando...' : 'Serviço indisponível');
      final color = ready
          ? const Color(0xFF2ECC9A)
          : (connecting ? const Color(0xFFF2B705) : const Color(0xFFFF5F57));
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    });
  }

  Widget _themeButton() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return MtechHoverLift(
      scale: 1.05,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await MyTheme.changeDarkMode(dark ? ThemeMode.light : ThemeMode.dark);
          if (mounted) setState(() {});
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  size: 15),
              const SizedBox(width: 6),
              Text(dark ? 'Escuro' : 'Claro',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _status(),
        const SizedBox(width: 10),
        _themeButton(),
        const SizedBox(width: 6),
      ],
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Ajustes manuais de layout: tamanho da interface (zoom), largura da
/// barra lateral e liberacao do arrasto dos divisores.
class MtechLayout {
  MtechLayout._();

  static const String _kEdit = 'mtech-layout-edit';
  static const String _kZoom = 'mtech-zoom';
  static const String _kLeft = 'mtech-left-width';
  static const double defaultLeft = 250.0;
  static const double minLeft = 220.0;
  static const double maxLeft = 420.0;

  static double? _left;

  static bool get editEnabled => bind.mainGetLocalOption(key: _kEdit) == 'Y';

  static Future<void> setEditEnabled(bool on) async {
    await bind.mainSetLocalOption(key: _kEdit, value: on ? 'Y' : '');
  }

  /// Zoom em porcentagem: de 100 a 150.
  static int get zoomPercent {
    final v = int.tryParse(bind.mainGetLocalOption(key: _kZoom)) ?? 100;
    if (v < 100) return 100;
    if (v > 150) return 150;
    return v;
  }

  static double get zoom => zoomPercent / 100.0;

  static Future<void> setZoomPercent(int p) async {
    await bind.mainSetLocalOption(key: _kZoom, value: p == 100 ? '' : '$p');
  }

  static double get leftWidth {
    _left ??= _load();
    return _left!;
  }

  static double _load() {
    final v = double.tryParse(bind.mainGetLocalOption(key: _kLeft));
    if (v == null) return defaultLeft;
    return v.clamp(minLeft, maxLeft).toDouble();
  }

  /// Muda a largura durante o arrasto (sem gravar).
  static void setLeftWidthTemp(double w) {
    _left = w.clamp(minLeft, maxLeft).toDouble();
  }

  static Future<void> saveLeftWidth() async {
    await bind.mainSetLocalOption(key: _kLeft, value: leftWidth.round().toString());
  }

  /// Volta tudo ao padrao.
  static Future<void> reset() async {
    _left = defaultLeft;
    await bind.mainSetLocalOption(key: _kEdit, value: '');
    await bind.mainSetLocalOption(key: _kZoom, value: '');
    await bind.mainSetLocalOption(key: _kLeft, value: '');
    await MtechOrder.clearAll();
  }
}

/// Ordem dos cartoes de computadores escolhida arrastando, por aba.
class MtechOrder {
  MtechOrder._();

  static const List<String> _tabs = [
    'recent peer',
    'fav peer',
    'discovered peer',
    'address book peer',
    'group peer',
  ];

  static String _key(String tab) =>
      'mtech-order-${tab.replaceAll(RegExp(r'[^A-Za-z0-9]'), '-')}';

  static List<String> load(String tab) {
    try {
      final v = bind.mainGetLocalOption(key: _key(tab));
      if (v.isEmpty) return [];
      return List<String>.from(jsonDecode(v));
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(String tab, List<String> ids) async {
    await bind.mainSetLocalOption(key: _key(tab), value: jsonEncode(ids));
  }

  /// Aplica a ordem guardada. Computadores novos ficam no fim.
  static List<Peer> apply(String tab, List<Peer> peers) {
    final order = load(tab);
    if (order.isEmpty) return peers;
    final index = <String, int>{};
    for (var i = 0; i < order.length; i++) {
      index[order[i]] = i;
    }
    final known = peers.where((p) => index.containsKey(p.id)).toList()
      ..sort((a, b) => index[a.id]!.compareTo(index[b.id]!));
    final rest = peers.where((p) => !index.containsKey(p.id)).toList();
    return [...known, ...rest];
  }

  /// Poe o cartao [dragged] na posicao do cartao [target].
  static Future<void> move(
      String tab, List<String> currentIds, String dragged, String target) async {
    final ids = [...currentIds];
    ids.remove(dragged);
    final t = ids.indexOf(target);
    ids.insert(t < 0 ? ids.length : t, dragged);
    await save(tab, ids);
  }

  static Future<void> clearAll() async {
    for (final t in _tabs) {
      await bind.mainSetLocalOption(key: _key(t), value: '');
    }
  }
}

/// Amplia toda a interface (como o zoom do navegador).
class MtechZoom extends StatelessWidget {
  final Widget child;
  const MtechZoom({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final z = MtechLayout.zoom;
    if ((z - 1.0).abs() < 0.01) return child;
    return LayoutBuilder(builder: (context, c) {
      if (!c.hasBoundedWidth || !c.hasBoundedHeight) return child;
      return ClipRect(
        child: Transform.scale(
          scale: z,
          alignment: Alignment.topLeft,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: c.maxWidth / z,
              height: c.maxHeight / z,
              child: child,
            ),
          ),
        ),
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart';
import 'package:provider/provider.dart';

/// Navegacao da coluna esquerda. Cada item abre uma aba da lista de
/// computadores: Sessao Recente, Favoritos, Descoberta, Lista de Enderecos
/// e Dispositivos acessiveis.
class MtechSidebar extends StatelessWidget {
  const MtechSidebar({Key? key}) : super(key: key);

  static const List<String> _labels = [
    'Sessão Recente',
    'Favoritos',
    'Descoberta',
    'Lista de Endereços',
    'Dispositivos acessíveis',
  ];
  static const List<IconData> _icons = [
    Icons.access_time_filled,
    Icons.star,
    Icons.explore,
    Icons.menu_book,
    Icons.devices,
  ];

  Widget _item(BuildContext context, PeerTabModel model, int index) {
    final selected = model.currentTab == index;
    final accent = Theme.of(context).colorScheme.secondary;
    return MtechHoverLift(
      scale: 1.03,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          model.setCurrentTabCachedPeers([]);
          model.setCurrentTab(index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: selected ? accent.withOpacity(0.2) : Colors.transparent,
            border: Border.all(
                color: selected ? accent.withOpacity(0.5) : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(_icons[index], size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.peerTabModel,
      child: Consumer<PeerTabModel>(builder: (context, model, child) {
        final items = model.visibleEnabledOrderedIndexs;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 6),
                child: Text('Navegação',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey)),
              ),
              for (final i in items) _item(context, model, i),
            ],
          ),
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/common/widgets/peers_view.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart';
import 'package:get/get.dart';

/// Grupos: as tags do catalogo de enderecos, com a quantidade de
/// computadores de cada uma. Ao clicar, abre a aba "Lista de Enderecos"
/// filtrada por aquele grupo. Fica oculto quando nao ha tags.
class MtechGroupsPanel extends StatelessWidget {
  const MtechGroupsPanel({Key? key}) : super(key: key);

  void _toggle(String tag) {
    final sel = gFFI.abModel.selectedTags;
    if (sel.contains(tag)) {
      sel.remove(tag);
    } else {
      sel.add(tag);
    }
    final tabs = gFFI.peerTabModel;
    final ab = PeerTabIndex.ab.index;
    if (tabs.visibleEnabledOrderedIndexs.contains(ab) &&
        tabs.currentTab != ab) {
      tabs.setCurrentTabCachedPeers([]);
      tabs.setCurrentTab(ab);
    }
    // Forca a lista a aplicar o filtro de novo.
    peerSearchText.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tags = gFFI.abModel.currentAbTags.toList();
      final peers = gFFI.abModel.currentAbPeers.toList();
      final selected = gFFI.abModel.selectedTags.toList();
      if (tags.isEmpty) return const SizedBox.shrink();
      return MtechSideCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Grupos',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final tag in tags)
              MtechHoverLift(
                scale: 1.02,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _toggle(tag),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: selected.contains(tag)
                          ? gFFI.abModel
                              .getCurrentAbTagColor(tag)
                              .withOpacity(0.25)
                          : Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: gFFI.abModel.getCurrentAbTagColor(tag),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(tag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ),
                        Text(
                            '${peers.where((p) => p.tags.contains(tag)).length}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

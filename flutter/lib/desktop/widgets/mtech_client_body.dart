import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_colors.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/utils/multi_window_manager.dart';
import 'package:provider/provider.dart';

/// Tela simplificada da versao CLIENTE: so mostra o codigo de acesso e
/// explica como liberar. Nao ha configuracoes nem conexao de saida.
/// A liberacao e sempre feita pela pessoa, que clica em "Aceitar" na janela
/// de conexao e pode encerrar o acesso a qualquer momento.
class MtechClientBody extends StatelessWidget {
  const MtechClientBody({Key? key}) : super(key: key);

  Widget _step(BuildContext context, int n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: MtechColors.brandNavy,
              shape: BoxShape.circle,
            ),
            child: Text('$n',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, child) {
        final id = model.serverId.text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 14),
            const Text('Suporte M-Tech',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const Text('Sessão de suporte remoto',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            MtechSideCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Seu código de acesso',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(id,
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w700)),
                      ),
                      MtechHoverLift(
                        child: SizedBox(
                          height: 30,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                Clipboard.setData(ClipboardData(text: id)),
                            icon: const Icon(Icons.copy_outlined, size: 15),
                            label: const Text('Copiar'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            MtechSideCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text('Como liberar o acesso',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  _step(context, 1, 'Informe o código acima ao técnico da M-Tech.'),
                  _step(context, 2,
                      'Quando ele pedir acesso, vai aparecer uma janela. Clique em Aceitar.'),
                  _step(context, 3,
                      'Para encerrar quando quiser, clique em Desconectar nessa janela ou feche este aplicativo.'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
              child: Column(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await rustDeskWinManager.closeAllSubWindows();
                      bind.mainGotoInstall();
                    },
                    icon: const Icon(Icons.download_done_outlined, size: 16),
                    label: const Text('Instalar para acesso completo'),
                  ),
                  const Text(
                      'Permite ao técnico controlar também as janelas de permissão do Windows.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        );
      }),
    );
  }
}

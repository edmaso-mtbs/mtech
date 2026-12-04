import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_colors.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:provider/provider.dart';

/// Liga/desliga o acesso nao supervisionado.
///
/// Ligado: o computador aceita conexoes apenas com a senha fixa, sem que
/// alguem precise clicar em "Aceitar" (aprovacao = senha, senha permanente).
/// Desligado: cada conexao precisa ser aceita manualmente no computador.
class MtechUnattendedPanel extends StatefulWidget {
  final EdgeInsetsGeometry margin;
  const MtechUnattendedPanel(
      {Key? key,
      this.margin = const EdgeInsets.only(left: 20, right: 11, top: 8, bottom: 6)})
      : super(key: key);

  @override
  State<MtechUnattendedPanel> createState() => _MtechUnattendedPanelState();
}

class _MtechUnattendedPanelState extends State<MtechUnattendedPanel> {
  bool _busy = false;
  String _msg = '';

  bool _isOn(ServerModel m) =>
      m.approveMode == 'password' && m.verificationMethod != kUseTemporaryPassword;

  Future<void> _apply(ServerModel model, bool on) async {
    if (on) {
      await model.setApproveMode('password');
      await model.setVerificationMethod(kUsePermanentPassword);
    } else {
      await model.setApproveMode('click');
    }
    await model.updatePasswordModel();
  }

  Future<void> _toggle(ServerModel model, bool on) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _msg = '';
    });
    try {
      if (on) {
        final hasPermanent =
            (await bind.mainGetCommon(key: 'permanent-password-set')) == 'true';
        if (!hasPermanent && !isChangePermanentPasswordDisabled()) {
          // Pede a senha fixa; o acesso so e ligado depois de ela ser definida.
          setPasswordDialog(notEmptyCallback: () async {
            await _apply(model, true);
            if (mounted) {
              setState(() => _msg = _resultMessage(model, true));
            }
          });
          return;
        }
      }
      await _apply(model, on);
      if (mounted) {
        setState(() => _msg = _resultMessage(model, on));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _msg = 'Não foi possível alterar. Tente de novo.');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _resultMessage(ServerModel model, bool wanted) {
    if (_isOn(model) == wanted) return '';
    return 'Na versão instalada, desbloqueie antes em Configurações > Segurança.';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, child) {
        final on = _isOn(model);
        return Container(
          margin: widget.margin,
          padding: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: MtechColors.brandRed, width: 2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Acesso não supervisionado',
                        style:
                            TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: on,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      activeColor: Colors.white,
                      activeTrackColor: MtechColors.brandNavy,
                      onChanged: _busy ? null : (v) => _toggle(model, v),
                    ),
                  ),
                ],
              ),
              Text(
                  on
                      ? 'Ligado: entra com a senha fixa, sem precisar aceitar no computador.'
                      : 'Desligado: cada conexão precisa ser aceita neste computador.',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              if (_msg.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_msg,
                      style: TextStyle(fontSize: 11, color: MtechColors.brandRed)),
                ),
            ],
          ),
        );
      }),
    );
  }
}

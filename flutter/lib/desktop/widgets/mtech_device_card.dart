import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/desktop/widgets/mtech_invite_dialog.dart';
import 'package:flutter_hbb/desktop/widgets/mtech_network_panel.dart';
import 'package:flutter_hbb/desktop/widgets/mtech_unattended_panel.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:provider/provider.dart';

/// Cartao "Este dispositivo": ID, senha, acesso nao supervisionado e rede.
class MtechDeviceCard extends StatelessWidget {
  const MtechDeviceCard({Key? key}) : super(key: key);

  Widget _small(String text) => Text(text,
      style: const TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey));

  Widget _button(String label, VoidCallback onPressed, {IconData? icon}) {
    return MtechHoverLift(
      child: SizedBox(
        height: 30,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.circle, size: icon == null ? 0 : 15),
          label: Text(label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, child) {
        final showOneTime = model.approveMode != 'click' &&
            model.verificationMethod != kUsePermanentPassword;
        final idText = model.serverId.text;
        final pwdText = showOneTime ? model.serverPasswd.text : '';
        return MtechGlassPanel(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          radius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _small('Este dispositivo'),
                  const Spacer(),
                  if (!bind.isDisableSettings())
                    Tooltip(
                      message: translate('Settings'),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => DesktopTabPage.onAddSetting(),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.settings_outlined, size: 20),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 36,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _small('Sua identificação'),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(idText,
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5)),
                          _button('Copiar', () {
                            Clipboard.setData(ClipboardData(text: idText));
                          }, icon: Icons.copy_outlined),
                          _button('Convidar',
                              () => showMtechInviteDialog(context),
                              icon: Icons.person_add_alt_1),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _small('Senha'),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(pwdText.isEmpty ? '-' : pwdText,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w700)),
                          if (showOneTime)
                            IconButton(
                              tooltip: translate('Refresh Password'),
                              icon: const Icon(Icons.refresh, size: 20),
                              onPressed: () => bind.mainUpdateTemporaryPassword(),
                            ),
                          if (!bind.isDisableSettings())
                            _button(
                                'Definir',
                                () => DesktopSettingPage.switch2page(
                                    SettingsTabKey.safety),
                                icon: Icons.edit_outlined),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 270,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        MtechUnattendedPanel(margin: EdgeInsets.zero),
                        MtechNetworkPanel(
                            margin: EdgeInsets.only(top: 14, bottom: 0)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

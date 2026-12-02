import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// Janela "Convidar": monta uma mensagem com o ID (e a senha, quando ela
/// vale) deste computador, para o tecnico ou outro usuario conectar nele.
/// A mensagem pode ser copiada ou enviada por WhatsApp ou e-mail.
void showMtechInviteDialog(BuildContext context) {
  final model = gFFI.serverModel;
  final id = model.serverId.text;
  final pwd = model.serverPasswd.text;
  final usesOneTime = model.approveMode != 'click' &&
      model.verificationMethod != kUsePermanentPassword;
  final usesPermanent = model.approveMode != 'click' &&
      model.verificationMethod == kUsePermanentPassword;

  final msg = StringBuffer()
    ..writeln('Convite de suporte remoto - Suporte M-Tech')
    ..writeln('ID: $id');
  if (usesOneTime && pwd.isNotEmpty) {
    msg.writeln('Senha: $pwd');
  }
  msg.write(
      'Abra o Suporte M-Tech, digite o ID em "Conexão Remota" e clique em Conectar.');
  if (usesPermanent) {
    msg.write(' Use a senha fixa combinada.');
  } else if (model.approveMode == 'click') {
    msg.write(' A conexão precisa ser aceita neste computador.');
  }
  final text = msg.toString();

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Convidar para conectar neste computador'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(dialogContext).dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(text),
            ),
            const SizedBox(height: 10),
            const Text(
                'Atenção: quem receber a senha consegue acessar este computador. '
                'Envie só para quem você confia.',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: text)),
          child: const Text('Copiar'),
        ),
        TextButton(
          onPressed: () => launchUrlString(
              'https://wa.me/?text=${Uri.encodeComponent(text)}'),
          child: const Text('WhatsApp'),
        ),
        TextButton(
          onPressed: () => launchUrlString(
              'mailto:?subject=${Uri.encodeComponent('Convite de suporte remoto - Suporte M-Tech')}&body=${Uri.encodeComponent(text)}'),
          child: const Text('E-mail'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}

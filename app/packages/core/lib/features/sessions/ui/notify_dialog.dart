import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

typedef NoticeData = ({String subject, String message});

class NotifyDialog extends StatefulWidget {
  const NotifyDialog({super.key});

  @override
  State<NotifyDialog> createState() => _NotifyDialogState();
}

class _NotifyDialogState extends State<NotifyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((subject: _subject.text.trim(), message: _message.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return AlertDialog(
      title: Text(strings.sessionsNotify),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.sessionsNoticeIntro),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('notice-subject'),
                controller: _subject,
                maxLength: 150,
                decoration: InputDecoration(labelText: strings.sessionsNoticeSubject),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? strings.sessionsNoticeSubjectRequired : null,
              ),
              TextFormField(
                key: const Key('notice-message'),
                controller: _message,
                maxLength: 5000,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: strings.sessionsNoticeMessage,
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? strings.sessionsNoticeMessageRequired : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.sessionsDialogCancel),
        ),
        FilledButton(
          key: const Key('notice-send'),
          onPressed: _submit,
          child: Text(strings.sessionsNoticeSend),
        ),
      ],
    );
  }
}

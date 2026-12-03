import 'package:flutter/material.dart';

import '../../../core/auth/user_dto.dart';
import '../../../l10n/core_localizations.dart';
import '../../auth/ui/validators.dart';

typedef NewUserData = ({String email, String displayName, UserRole role});

class CreateUserDialog extends StatefulWidget {
  const CreateUserDialog({super.key});

  @override
  State<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  UserRole _role = UserRole.user;

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop<NewUserData>((
      email: _emailController.text.trim(),
      displayName: _nameController.text.trim(),
      role: _role,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CoreLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.createUserTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('new-user-email'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.createUserEmailLabel),
                validator: emailValidator(l10n),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('new-user-name'),
                controller: _nameController,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.createUserNameLabel),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? l10n.createUserNameRequired : null,
              ),
              const SizedBox(height: 16),
              SegmentedButton<UserRole>(
                key: const Key('new-user-role'),
                showSelectedIcon: false,
                segments: [
                  for (final role in UserRole.values)
                    ButtonSegment(value: role, label: Text(role.label)),
                ],
                selected: {_role},
                onSelectionChanged: (selection) => setState(() => _role = selection.first),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.createUserCancel),
        ),
        FilledButton(
          key: const Key('new-user-submit'),
          onPressed: _submit,
          child: Text(l10n.createUserSubmit),
        ),
      ],
    );
  }
}

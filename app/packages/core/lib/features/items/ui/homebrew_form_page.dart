import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../data/items_controllers.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart' show ItemSummary;
import 'item_feedback.dart';

class HomebrewFormPage extends ConsumerStatefulWidget {
  const HomebrewFormPage({super.key, required this.campaignId, this.editing});

  final String campaignId;

  final ItemSummary? editing;

  @override
  ConsumerState<HomebrewFormPage> createState() => _HomebrewFormPageState();
}

class _HomebrewFormPageState extends ConsumerState<HomebrewFormPage> {
  final _formKey = GlobalKey();
  bool _busy = false;

  Future<void> _save() async {
    final l = context.l10n;
    final form = _formKey.currentState;
    if (form is! ItemFormReader) return;
    final reader = form as ItemFormReader;
    if (!reader.validate()) return;
    final input = reader.readTemplate();
    final editing = widget.editing;
    final actions = ref.read(homebrewActionsProvider);
    setState(() => _busy = true);
    final done = await runItemAction(
      context,
      () async {
        if (editing == null) {
          await actions.create(widget.campaignId, input);
        } else {
          await actions.update(widget.campaignId, editing.id, input);
        }
      },
      success: editing == null ? l.homebrewCreated : l.itemsUpdated,
      errors: {404: l.homebrewMissing},
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;
    final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
    Widget body;
    if (editing == null) {
      body = _FormBody(
        form: system.itemFormSection(ItemFormScope(formKey: _formKey, templateMode: true)),
        busy: _busy,
        onSave: _save,
      );
    } else {
      final template = system.itemTemplate(editing.id);
      body = ref
          .watch(template)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) =>
                ItemsErrorView(error: error, onRetry: () => ref.invalidate(template)),
            data: (detail) => _FormBody(
              form: system.itemFormSection(
                ItemFormScope(formKey: _formKey, template: detail, templateMode: true),
              ),
              busy: _busy,
              onSave: _save,
            ),
          );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? context.l10n.homebrewNew : context.l10n.homebrewEditTitle),
      ),
      body: body,
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({required this.form, required this.busy, required this.onSave});

  final Widget? form;
  final bool busy;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        ?form,
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('homebrew-save'),
          onPressed: busy ? null : onSave,
          icon: const Icon(Icons.check),
          label: Text(context.l10n.itemsSave),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/markdown_view.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import 'session_widgets.dart';

class SummaryEditor extends ConsumerStatefulWidget {
  const SummaryEditor({super.key, required this.session});

  final Session session;

  @override
  ConsumerState<SummaryEditor> createState() => _SummaryEditorState();
}

class _SummaryEditorState extends ConsumerState<SummaryEditor> {
  late final TextEditingController _text;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.session.summaryMarkdown ?? '');
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final strings = context.l10n;
    final router = GoRouter.of(context);
    final removing = _text.text.trim().isEmpty;
    setState(() => _saving = true);
    final done = await runAction(
      context,
      () => ref.read(sessionControllerProvider(widget.session.id).notifier).setSummary(_text.text),
      success: removing ? strings.sessionsSummaryRemoved : strings.sessionsSummarySaved,
      describe: describeSessionError,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (done && router.canPop()) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final session = widget.session;
    final heading = sessionHeading(session.number, session.title, strings);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.sessionsSummaryTitle),
          actions: [
            OfflineAware(
              builder: (context, canWrite) => TextButton(
                key: const Key('summary-save'),
                onPressed: _saving || !canWrite ? null : _save,
                child: Text(strings.sessionsSave),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('summary-tab-edit'), text: strings.sessionsEdit),
              Tab(key: const Key('summary-tab-preview'), text: strings.sessionsPreview),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(heading, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('summary-field'),
                  controller: _text,
                  minLines: 12,
                  maxLines: null,
                  maxLength: 100000,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    labelText: strings.sessionsSummaryField,
                    helperText: strings.sessionsSummaryHelper,
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            AnimatedBuilder(
              animation: _text,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(heading, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (_text.text.trim().isEmpty)
                    Text(strings.sessionsSummaryPreviewEmpty)
                  else
                    MarkdownView(key: const Key('summary-preview'), data: _text.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

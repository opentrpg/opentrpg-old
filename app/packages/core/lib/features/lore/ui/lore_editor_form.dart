import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_visibility.dart';
import '../../../core/files/image_upload.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/network/api_error.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/lore_controllers.dart';
import '../data/models.dart';
import 'lore_attachments_editor.dart';
import 'lore_editor_fields.dart';
import 'lore_editor_preview.dart';

class LoreEditorForm extends ConsumerStatefulWidget {
  const LoreEditorForm({super.key, required this.campaignId, this.entry, this.initialParentId});

  final String campaignId;
  final LoreEntry? entry;
  final String? initialParentId;

  @override
  ConsumerState<LoreEditorForm> createState() => _LoreEditorFormState();
}

class _LoreEditorFormState extends ConsumerState<LoreEditorForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late LoreCategory _category;
  late ContentVisibility _visibility;
  String? _parentId;
  String? _coverFileId;
  late List<LoreAttachment> _existing;
  final _removed = <String>[];
  final _added = <StoredFile>[];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _title = TextEditingController(text: entry?.title ?? '');
    _content = TextEditingController(text: entry?.contentMarkdown ?? '');
    _category = entry?.category ?? LoreCategory.note;
    _visibility = entry?.visibility ?? ContentVisibility.players;
    _parentId = entry?.parentId ?? widget.initialParentId;
    _coverFileId = entry?.coverFileId;
    _existing = [...?entry?.attachments];
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _attachImage() async {
    final stored = await pickAndUploadImage(
      context,
      ref,
      kind: FileKind.loreAttachment,
      campaignId: widget.campaignId,
    );
    if (stored == null || !mounted) return;
    setState(() => _added.add(stored));
  }

  void _removeExisting(LoreAttachment attachment) => setState(() {
    _existing.remove(attachment);
    _removed.add(attachment.id);
    if (_coverFileId == attachment.fileId) _coverFileId = null;
  });

  void _removeAdded(StoredFile file) => setState(() {
    _added.remove(file);
    if (_coverFileId == file.id) _coverFileId = null;
  });

  void _toggleCover(String fileId) =>
      setState(() => _coverFileId = _coverFileId == fileId ? null : fileId);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(loreControllerProvider(widget.campaignId).notifier);
    final draft = LoreDraft(
      title: _title.text.trim(),
      category: _category,
      visibility: _visibility,
      contentMarkdown: _content.text,
      parentId: _parentId,
      coverFileId: _coverFileId,
    );
    final entry = widget.entry;
    final router = GoRouter.of(context);
    final l10n = context.l10n;
    setState(() => _saving = true);
    final done = await runAction(
      context,
      () async {
        if (entry == null) {
          await controller.create(draft, attachFileIds: [for (final f in _added) f.id]);
        } else {
          await controller.save(
            entry.id,
            draft,
            addFileIds: [for (final f in _added) f.id],
            removeAttachmentIds: _removed,
          );
        }
      },
      success: entry == null ? l10n.loreEditorCreated : l10n.loreEditorSaved,
      describe: describeContentError,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (done && router.canPop()) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = widget.entry;
    final all = ref.watch(loreControllerProvider(widget.campaignId)).value ?? const [];
    final excluded = entry == null ? const <String>{} : descendantsOf(entry.id, all);
    final parents = all.where((e) => !excluded.contains(e.id)).toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    final parentValue = parents.any((e) => e.id == _parentId) ? _parentId : null;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(entry == null ? l10n.loreEditorNewTitle : l10n.loreEditorEditTitle),
          actions: [
            OfflineAware(
              builder: (context, canWrite) => TextButton(
                key: const Key('lore-save'),
                onPressed: _saving || !canWrite ? null : _save,
                child: Text(l10n.loreEditorSave),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('lore-tab-edit'), text: l10n.loreEditorTabEdit),
              Tab(key: const Key('lore-tab-preview'), text: l10n.loreEditorTabPreview),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            LoreEditorFields(
              formKey: _formKey,
              title: _title,
              content: _content,
              category: _category,
              onCategory: (value) => setState(() => _category = value),
              visibility: _visibility,
              onVisibility: (value) => setState(() => _visibility = value),
              parents: parents,
              parentValue: parentValue,
              onParent: (value) => setState(() => _parentId = value),
              gm: ref.watchGm(context, widget.campaignId),
              attachments: LoreAttachmentsEditor(
                existing: _existing,
                added: _added,
                coverFileId: _coverFileId,
                onAdd: _attachImage,
                onRemoveExisting: _removeExisting,
                onRemoveAdded: _removeAdded,
                onToggleCover: _toggleCover,
              ),
            ),
            LoreEditorPreview(title: _title, content: _content, all: all),
          ],
        ),
      ),
    );
  }
}

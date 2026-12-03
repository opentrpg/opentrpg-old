import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/search_filter_bar.dart';
import '../../../../l10n/core_l10n.dart';
import '../../data/models.dart';

class MessagesList extends StatefulWidget {
  const MessagesList({
    super.key,
    required this.messages,
    required this.subtitleOf,
    required this.onOpen,
  });

  static const searchFrom = 6;

  final List<DirectMessage> messages;
  final String Function(DirectMessage message) subtitleOf;
  final ValueChanged<DirectMessage> onOpen;

  @override
  State<MessagesList> createState() => _MessagesListState();
}

class _MessagesListState extends State<MessagesList> {
  ListQuery _query = const ListQuery();

  static String _textOf(DirectMessage m) => '${m.characterName}\n${m.senderDisplayName}\n${m.body}';

  static int _newestFirst(DirectMessage a, DirectMessage b) {
    if (a.sentAt == null || b.sentAt == null) return a.sentAt == null ? 1 : -1;
    return b.sentAt!.compareTo(a.sentAt!);
  }

  List<ListFilter<DirectMessage>> _filters(CoreLocalizations l) {
    final names = <String, String>{for (final m in widget.messages) m.characterId: m.characterName};
    final characters = names.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    return [
      if (widget.messages.any((m) => !m.isRead))
        ListFilter(id: 'unread', label: l.sessionInboxUnread, matches: (m) => !m.isRead),
      if (characters.length > 1)
        for (final c in characters)
          ListFilter(
            id: 'character-${c.key}',
            label: c.value,
            matches: (m) => m.characterId == c.key,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final filters = _filters(l);
    final shown = applyListQuery(widget.messages, _query, textOf: _textOf, filters: filters);
    final unread = shown.where((m) => !m.isRead).toList()..sort(_newestFirst);
    final read = shown.where((m) => m.isRead).toList()..sort(_newestFirst);
    Widget header(String text, Key key) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 2),
      child: Text(
        text,
        key: key,
        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchFilterBar<DirectMessage>(
          keyPrefix: 'messages',
          items: widget.messages,
          textOf: _textOf,
          filters: filters,
          query: _query,
          showSearch: widget.messages.length >= MessagesList.searchFrom,
          hintText: l.sessionInboxSearch,
          padding: const EdgeInsets.only(top: 8),
          onChanged: (query) => setState(() => _query = query),
        ),
        if (shown.isEmpty)
          Padding(
            key: const Key('messages-no-match'),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.sessionInboxNoMatch),
          ),
        if (unread.isNotEmpty) ...[
          header(l.sessionInboxUnreadHeader(unread.length), const Key('messages-unread-header')),
          for (final m in unread) _row(context, m),
        ],
        if (read.isNotEmpty && unread.isNotEmpty)
          header(l.sessionInboxReadHeader, const Key('messages-read-header')),
        for (final m in read) _row(context, m),
      ],
    );
  }

  Widget _row(BuildContext context, DirectMessage m) {
    final tokens = context.tokens;
    return ListTile(
      key: Key('message-${m.id}'),
      contentPadding: EdgeInsets.zero,
      leading: m.isRead
          ? AppIcon(AppIcons.envelope, color: tokens.boneMuted)
          : AppIcon(AppIcons.seal, color: tokens.arcaneText),
      title: Text(
        m.body.split('\n').first,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: m.isRead ? null : const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(widget.subtitleOf(m)),
      onTap: () => widget.onOpen(m),
    );
  }
}

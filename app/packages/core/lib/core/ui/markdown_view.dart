import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../files/authenticated_image.dart';
import 'legacy_material_scope.dart';

const loreLinkScheme = 'lore';

final _wikiLink = RegExp(r'\[\[([^\[\]|\n]+?)(?:\|([^\[\]\n]+?))?\]\]');

String expandWikiLinks(String markdown, {Map<String, String> titles = const {}}) {
  return markdown.replaceAllMapped(_wikiLink, (match) {
    final slug = match.group(1)!.trim();
    if (slug.isEmpty) return match.group(0)!;
    final label = (match.group(2) ?? titles[slug] ?? slug).trim().replaceAll(']', r'\]');
    return '[$label]($loreLinkScheme:${Uri.encodeComponent(slug)})';
  });
}

String? loreSlugOfHref(String? href) {
  if (href == null || !href.startsWith('$loreLinkScheme:')) return null;
  return Uri.decodeComponent(href.substring(loreLinkScheme.length + 1));
}

class MarkdownView extends StatelessWidget {
  const MarkdownView({
    super.key,
    required this.data,
    this.titles = const {},
    this.onLoreLink,
    this.selectable = false,
  });

  final String data;

  final Map<String, String> titles;
  final ValueChanged<String>? onLoreLink;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LegacyMaterialScope(child: Builder(builder: (context) => _body(context, theme)));
  }

  Widget _body(BuildContext context, ThemeData theme) {
    return MarkdownBody(
      data: expandWikiLinks(data, titles: titles),
      selectable: selectable,
      styleSheet: MarkdownStyleSheet.fromTheme(LegacyMaterialScope.themeOf(context)).copyWith(
        a: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline),
      ),
      onTapLink: (text, href, title) {
        final slug = loreSlugOfHref(href);
        if (slug != null) onLoreLink?.call(slug);
      },
      imageBuilder: (uri, title, alt) {
        final isServerFile = !uri.hasScheme && uri.path.startsWith('/api/v1/files/');
        if (!isServerFile) return Text(alt ?? '', style: theme.textTheme.bodySmall);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AuthenticatedImage(url: uri.path, fit: BoxFit.contain, height: 220),
        );
      },
    );
  }
}

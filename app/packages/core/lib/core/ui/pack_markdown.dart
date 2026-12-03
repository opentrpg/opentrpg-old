import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';

import '../systems/system_registry.dart';
import 'legacy_material_scope.dart';
import 'text_format.dart';

typedef CatalogLinkHandler = void Function(BuildContext context, String type, String index);

final packTextExtensions = md.ExtensionSet(const [md.TableSyntax()], const []);

void openCatalogLink(BuildContext context, String type, String index) => ProviderScope.containerOf(
  context,
  listen: false,
).read(defaultGameSystemUiProvider).openCatalogLink(context, type, index);

class PackMarkdown extends StatelessWidget {
  const PackMarkdown(this.text, {super.key, this.style, this.onCatalogLink});

  final String text;
  final TextStyle? style;
  final CatalogLinkHandler? onCatalogLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LegacyMaterialScope(
      child: Builder(
        builder: (inner) {
          final sheet = MarkdownStyleSheet.fromTheme(LegacyMaterialScope.themeOf(inner));
          return MarkdownBody(
            data: richTextToMarkdown(text),
            selectable: true,
            extensionSet: packTextExtensions,
            styleSheet: sheet.copyWith(
              p: style ?? sheet.p,
              tableBody: style ?? sheet.tableBody,
              listBullet: style ?? sheet.listBullet,
              a: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline),
            ),
            onTapLink: (text, href, title) {
              final link = catalogLinkOf(href);
              if (link == null) return;
              (onCatalogLink ?? openCatalogLink)(context, link.type, link.index);
            },
            imageBuilder: (uri, title, alt) => Text(alt ?? '', style: style),
          );
        },
      ),
    );
  }
}

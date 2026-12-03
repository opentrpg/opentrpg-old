import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/core_l10n.dart';

class AttributionPage extends ConsumerWidget {
  const AttributionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final credits = [for (final system in ref.watch(gameSystemsProvider)) ...system.attributions];
    return Scaffold(
      appBar: AppBar(title: Text(l.attributionPageTitle)),
      body: ListView(
        key: const Key('attributions-list'),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (credits.isNotEmpty) ...[
            SectionHeader(l.attributionPageRules),
            for (final credit in credits) _RulesCredit(credit: credit),
          ],
          SectionHeader(l.attributionPageFonts),
          ParchmentCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.attributionPageFontsText,
                  key: const Key('attributions-fonts'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                _LicenseTile(
                  key: Key('attributions-license-almendra'),
                  font: 'Almendra',
                  asset: 'assets/licenses/OFL-Almendra.txt',
                ),
                _LicenseTile(
                  key: Key('attributions-license-source-sans'),
                  font: 'Source Sans 3',
                  asset: 'assets/licenses/OFL-SourceSans3.txt',
                ),
                _LicenseTile(
                  key: Key('attributions-license-cinzel'),
                  font: 'Cinzel',
                  asset: 'assets/licenses/OFL-Cinzel.txt',
                ),
                _LicenseTile(
                  key: Key('attributions-license-im-fell-english'),
                  font: 'IM Fell English',
                  asset: 'assets/licenses/OFL-IMFellEnglish.txt',
                ),
                _LicenseTile(
                  key: Key('attributions-license-atkinson'),
                  font: 'Atkinson Hyperlegible Next',
                  asset: 'assets/licenses/OFL-AtkinsonHyperlegibleNext.txt',
                ),
                _LicenseTile(
                  key: Key('attributions-license-lora'),
                  font: 'Lora',
                  asset: 'assets/licenses/OFL-Lora.txt',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesCredit extends ConsumerWidget {
  const _RulesCredit({required this.credit});

  final SystemAttribution credit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverText = credit.serverText;
    final text = serverText == null ? null : ref.watch(serverText).value;
    return ParchmentCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text == null || text.isEmpty ? credit.text : text,
            key: Key('attributions-${credit.id}'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          _LicenseTile(
            key: Key('attributions-license-${credit.licenseId}'),
            title: credit.licenseTitle,
            asset: credit.licenseAsset,
          ),
        ],
      ),
    );
  }
}

class _LicenseTile extends StatelessWidget {
  const _LicenseTile({super.key, this.title, this.font, required this.asset});

  final String? title;
  final String? font;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(
        title ?? context.l10n.attributionPageLicense(font ?? ''),
        style: Theme.of(context).textTheme.titleSmall,
      ),
      children: [
        FutureBuilder<String>(
          future: rootBundle.loadString(asset),
          builder: (context, snapshot) {
            final text =
                snapshot.data ?? (snapshot.hasError ? context.l10n.attributionPageLoadFailed : '');
            return Align(
              alignment: Alignment.centerLeft,
              child: SelectableText(text, style: Theme.of(context).textTheme.bodySmall),
            );
          },
        ),
      ],
    );
  }
}

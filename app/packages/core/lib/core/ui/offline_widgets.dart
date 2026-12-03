import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import '../cache/stale_data.dart';
import '../network/connectivity.dart';

String get needsConnectionMessage => lookupCoreLocalizations(deviceLocale()).offlineNeedsConnection;

String describeDataAge(DateTime fetchedAt, DateTime now, [CoreLocalizations? l10n]) {
  final l = l10n ?? lookupCoreLocalizations(deviceLocale());
  final age = now.difference(fetchedAt);
  if (age.inMinutes < 1) return l.offlineAgeMoment;
  if (age.inHours < 1) return l.offlineAgeMinutes(age.inMinutes);
  if (age.inDays < 1) return l.offlineAgeHours(age.inHours);
  return l.offlineAgeDays(age.inDays);
}

String offlineBannerText(DateTime fetchedAt, DateTime now, [CoreLocalizations? l10n]) {
  final l = l10n ?? lookupCoreLocalizations(deviceLocale());
  return l.offlineBanner(describeDataAge(fetchedAt, now, l));
}

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.scopes});

  final List<StaleScope> scopes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DateTime? oldest;
    for (final scope in scopes) {
      final since = ref.watch(staleSinceProvider(scope));
      if (since != null && (oldest == null || since.isBefore(oldest))) oldest = since;
    }
    if (oldest == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: const Key('offline-banner'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, size: 18, color: scheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                offlineBannerText(oldest.toLocal(), DateTime.now(), context.l10n),
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OfflineAware extends ConsumerWidget {
  const OfflineAware({super.key, required this.builder});

  final Widget Function(BuildContext context, bool canWrite) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canWrite = ref.watch(canWriteProvider);
    final child = builder(context, canWrite);
    return canWrite ? child : Tooltip(message: context.l10n.offlineNeedsConnection, child: child);
  }
}

class OfflineAwareFab extends ConsumerWidget {
  const OfflineAwareFab({
    super.key,
    this.fabKey,
    required this.onPressed,
    required this.icon,
    this.label,
    this.tooltip,
  });

  final Key? fabKey;
  final VoidCallback onPressed;
  final Widget icon;

  final Widget? label;
  final String? tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canWrite = ref.watch(canWriteProvider);
    final scheme = Theme.of(context).colorScheme;
    final background = canWrite ? null : scheme.onSurface.withValues(alpha: 0.12);
    final foreground = canWrite ? null : scheme.onSurface.withValues(alpha: 0.38);
    final elevation = canWrite ? null : 0.0;
    final tip = canWrite ? tooltip : context.l10n.offlineNeedsConnection;
    final callback = canWrite ? onPressed : null;

    final label = this.label;
    if (label != null) {
      return FloatingActionButton.extended(
        key: fabKey,
        onPressed: callback,
        icon: icon,
        label: label,
        tooltip: tip,
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: elevation,
      );
    }
    return FloatingActionButton(
      key: fabKey,
      onPressed: callback,
      tooltip: tip,
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: elevation,
      child: icon,
    );
  }
}

class OfflineBannerLayout extends StatelessWidget {
  const OfflineBannerLayout({super.key, required this.scopes, required this.child});

  final List<StaleScope> scopes;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      OfflineBanner(scopes: scopes),
      Expanded(child: child),
    ],
  );
}

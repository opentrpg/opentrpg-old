import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import '../requirements/requirement.dart';

String requirementText(Requirement requirement, [CoreLocalizations? l10n]) {
  final l = l10n ?? lookupCoreLocalizations(deviceLocale());
  final label = requirement.label;
  return switch (requirement.state) {
    RequirementState.met => label,
    RequirementState.unmet =>
      requirement.reason == null
          ? l.requirementUnmet(label)
          : l.requirementUnmetReason(label, _lowerFirst(requirement.reason!)),
    RequirementState.judged => l.requirementJudged(label),
    RequirementState.unknown => l.requirementUnknown(label),
  };
}

String requirementSemantics(Requirement requirement, [CoreLocalizations? l10n]) {
  final l = l10n ?? lookupCoreLocalizations(deviceLocale());
  return switch (requirement.state) {
    RequirementState.met => l.requirementMetSemantics(requirement.label),
    RequirementState.unmet => requirementText(requirement, l),
    RequirementState.judged => l.requirementJudgedSemantics(requirement.label),
    RequirementState.unknown => l.requirementUnknownSemantics(requirement.label),
  };
}

String _lowerFirst(String text) =>
    text.isEmpty ? text : '${text[0].toLowerCase()}${text.substring(1)}';

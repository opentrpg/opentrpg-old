import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/motion/level_up_celebration.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/ui/fitting_app_bar.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import 'choice_step.dart';
import 'class_step.dart';
import 'hit_points_step.dart';
import 'level_up_bottom_bar.dart';
import 'level_up_progress_rail.dart';
import 'level_up_step_info.dart';
import 'review_step.dart';
import '../wizard_close_button.dart';

export 'level_up_bottom_bar.dart';
export 'level_up_progress_rail.dart';
export 'level_up_step_info.dart';

class LevelUpPage extends ConsumerStatefulWidget {
  const LevelUpPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<LevelUpPage> createState() => _LevelUpPageState();
}

class _LevelUpPageState extends ConsumerState<LevelUpPage> {
  final _pages = PageController();
  int? _attemptedStep;

  LevelUpController get _controller =>
      ref.read(levelUpControllerProvider(widget.characterId).notifier);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    final step = ref.read(levelUpControllerProvider(widget.characterId)).step;
    final error = _controller.next();
    setState(() => _attemptedStep = error == null ? null : step);
  }

  Future<void> _confirm() async {
    final state = ref.read(levelUpControllerProvider(widget.characterId));
    final level = state.plan?.targetLevel ?? 0;
    final campaignId = state.character?.campaignId;
    final ok = await _controller.submit();
    if (!ok || !mounted) return;
    await showLevelUpCelebration(context, level: level, title: context.l5e.levelUpCelebrationTitle);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      final target = ref.read(levelUpControllerProvider(widget.characterId)).completed;
      final campaign = target?.campaignId ?? campaignId;
      context.go(
        campaign == null
            ? AppRoutes.character(widget.characterId)
            : AppRoutes.campaignPlayerView(campaign),
      );
    }
  }

  void _syncPage(int step) {
    if (!_pages.hasClients) return;
    if (MotionScope.reducedOf(context)) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final provider = levelUpControllerProvider(widget.characterId);
    final state = ref.watch(provider);
    ref.listen(provider.select((s) => s.step), (_, step) => _syncPage(step));
    final steps = state.steps;
    final step = state.step.clamp(0, steps.length - 1);
    final current = steps[step];
    final error = _attemptedStep == step ? state.validate(step) : null;
    final name = state.character?.name;
    final theme = Theme.of(context);
    return Scaffold(
      key: const Key('levelup-page'),
      appBar: fittingTitleAppBar(
        context,
        title: name == null ? l.levelUpTitle : l.levelUpTitleNamed(name),
        titleKey: const Key('levelup-title'),
        leadingButton: WizardCloseButton(characterId: widget.characterId),
        actionCount: 1,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                l.levelUpStepFraction(step + 1, steps.length),
                key: const Key('levelup-step-count'),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LevelUpProgressRail(
            state: state,
            steps: steps,
            current: step,
            onTap: (i) {
              if (i < step) _controller.goTo(i);
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.levelUpStepCounter(step + 1, steps.length, levelUpStepTitle(l, state, current)),
                key: const Key('levelup-step-title'),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: steps.length,
              itemBuilder: (context, i) =>
                  KeyedSubtree(key: Key('levelup-${steps[i].id}'), child: _buildStep(steps[i])),
            ),
          ),
        ],
      ),
      bottomNavigationBar: LevelUpBottomBar(
        state: state,
        step: step,
        error: error,
        onBack: _controller.back,
        onNext: _next,
        onConfirm: _confirm,
      ),
    );
  }

  Widget _buildStep(LevelUpStep step) => switch (step.kind) {
    LevelUpStepKind.classChoice => LevelUpClassStep(characterId: widget.characterId),
    LevelUpStepKind.hitPoints => LevelUpHitPointsStep(characterId: widget.characterId),
    LevelUpStepKind.choice => LevelUpChoiceStep(
      characterId: widget.characterId,
      choiceKey: step.choiceKey!,
    ),
    LevelUpStepKind.review => LevelUpReviewStep(characterId: widget.characterId),
  };
}

import 'dart:math' as math;

import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:material_ui/material_ui.dart';

class BelloraWordmark extends StatelessWidget {
  const BelloraWordmark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return Semantics(
      header: true,
      label: 'Bellora',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bellora',
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontWeight: FontWeight.w400,
              fontSize: size,
              height: 1.15,
              letterSpacing: size * 0.04,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          const GoldRule(width: 56),
        ],
      ),
    );
  }
}

class GoldRule extends StatelessWidget {
  const GoldRule({super.key, this.width = 56});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: 1,
        color: BelloraColors.of(context).gold,
      ),
    );
  }
}

class GoldDiamond extends StatelessWidget {
  const GoldDiamond({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        width: 12,
        height: 12,
        child: Center(
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                border: Border.all(
                  color: BelloraColors.of(context).gold,
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BelloraPrimaryButton extends StatelessWidget {
  const BelloraPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: BelloraSpacing.buttonHeight,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

class BelloraSecondaryButton extends StatelessWidget {
  const BelloraSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: BelloraSpacing.buttonHeight,
      ),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Small "Required" / "Optional" tag shown on every questionnaire question.
class RequirementTag extends StatelessWidget {
  const RequirementTag({super.key, required this.required});

  final bool required;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return Semantics(
      label: required ? 'Required question' : 'Optional question',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: required ? colors.surfaceWarm : colors.accentTint,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          required ? 'Required' : 'Optional',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 12,
            height: 16 / 12,
            letterSpacing: 0.4,
            fontWeight: FontWeight.w500,
            color: required ? colors.textSecondary : colors.accent,
          ),
        ),
      ),
    );
  }
}

/// Gently scales its child to 0.98 while pressed. Visual only; the child
/// still handles the tap.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !reduceMotion ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// One quiet dot per chapter. Finished chapters are wine, the current
/// chapter is a champagne ring, and the rest are faint outlines.
class ChapterDots extends StatelessWidget {
  const ChapterDots({
    super.key,
    required this.count,
    required this.completed,
    this.current,
  });

  final int count;
  final int completed;

  /// 1-based current chapter, while answering questions.
  final int? current;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$completed of $count chapters done',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= count; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                width: i == current ? 9 : 7,
                height: i == current ? 9 : 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= completed
                      ? colors.accent.withValues(alpha: 0.8)
                      : const Color(0x00000000),
                  border: Border.all(
                    color: i == current
                        ? colors.gold
                        : i <= completed
                        ? colors.accent.withValues(alpha: 0.8)
                        : colors.controlOutline.withValues(alpha: 0.45),
                    width: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One quiet line: why this question helps find the right person.
class WhyItHelps extends StatelessWidget {
  const WhyItHelps({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(padding: EdgeInsets.only(top: 2), child: GoldDiamond()),
        const SizedBox(width: BelloraSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class SmallCapsLabel extends StatelessWidget {
  const SmallCapsLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w500,
        color: BelloraColors.of(context).goldText,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.label,
  });

  final String title;
  final String body;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            children: [
              const GoldDiamond(),
              const SizedBox(width: BelloraSpacing.xs),
              SmallCapsLabel(label: label!),
            ],
          ),
          const SizedBox(height: BelloraSpacing.md),
        ],
        Text(title, style: text.headlineMedium),
        const SizedBox(height: BelloraSpacing.sm),
        Text(
          body,
          style: text.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class QuietPanel extends StatelessWidget {
  const QuietPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: BorderRadius.circular(BelloraSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.all(BelloraSpacing.screen),
        child: child,
      ),
    );
  }
}

class BelloraPage extends StatelessWidget {
  const BelloraPage({super.key, required this.child, this.footer, this.onBack});

  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: BelloraSpacing.maxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BelloraSpacing.screen,
              ),
              child: Column(
                children: [
                  if (onBack != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: onBack,
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                  Expanded(child: child),
                  if (footer != null) ...[
                    const SizedBox(height: BelloraSpacing.sm),
                    footer!,
                    const SizedBox(height: BelloraSpacing.sm),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PrivacyLine extends StatelessWidget {
  const PrivacyLine({super.key, required this.label, required this.icons});

  final String label;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final icon in icons) ...[
          Icon(icon, size: 18, color: colors.goldText),
          const SizedBox(width: BelloraSpacing.xs),
        ],
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

void showSavedDialog(BuildContext context, VoidCallback onHome) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Saved'),
        content: const Text("You can finish later; we'll keep your place."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onHome();
            },
            child: const Text('Back to home'),
          ),
        ],
      );
    },
  );
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One step of the order wizard. `implemented == false` marks a step
/// that is not built yet — inactive, non-done steps get a "(soon)"
/// tag next to their label.
class WizardStep {
  final String id;
  final String label;
  final bool implemented;

  const WizardStep({
    required this.id,
    required this.label,
    this.implemented = true,
  });
}

/// Step indicator for the order wizard — ports
/// web/src/components/WizardStepper.tsx. Steps are data, so later
/// steps are added by extending the list. A step with number
/// n < currentStep is done (check icon on navy-700), n == currentStep
/// is active (accent gradient), n > currentStep is upcoming (navy-800
/// border, neutral-500 number). Labels hide below 600px width; the
/// connector between steps is 16px wide (32px at >=600px).
class WizardStepper extends StatelessWidget {
  final List<WizardStep> steps;
  final int currentStep; // 1-based

  const WizardStepper({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Tailwind `hidden sm:inline` labels + `w-4 sm:w-8` connectors,
        // at the 600px breakpoint used across the app (form_grid.dart).
        final wide = constraints.maxWidth >= 600;
        final gap = wide ? 12.0 : 8.0; // gap-2 sm:gap-3
        final connectorWidth = wide ? 32.0 : 16.0; // w-4 sm:w-8
        final items = <Widget>[
          for (var i = 0; i < steps.length; i++) ...[
            _buildCircle(steps[i], i + 1),
            if (wide) _buildLabel(steps[i], i + 1),
            if (i + 1 < steps.length) _buildConnector(i + 1, connectorWidth),
          ],
        ];
        // Scrolls horizontally on narrow wide-layouts so long step
        // lists cannot overflow the Row.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                items[i],
              ],
            ],
          ),
        );
      },
    );
  }

  /// 32x32 rounded-full circle: check (done), accent-gradient number
  /// (active), or bordered number (upcoming).
  Widget _buildCircle(WizardStep step, int n) {
    final done = n < currentStep;
    final active = n == currentStep;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active ? AppDecorations.accentGradient : null,
        color: !active && done ? AppColors.navy700 : null,
        border: !active && !done ? Border.all(color: AppColors.navy800) : null,
        // shadow-md shadow-black/40
        boxShadow: AppDecorations.shadowMd,
      ),
      child: Center(
        child: done
            ? Icon(Icons.check, size: 16, color: AppColors.white)
            : Text(
                '$n',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: active ? AppColors.onAccent : AppColors.neutral500,
                ),
              ),
      ),
    );
  }

  /// Step label (text-sm font-medium); active is white, done is
  /// neutral-300, upcoming is neutral-500. Unimplemented upcoming
  /// steps get a "(soon)" tag (text-xs neutral-600).
  Widget _buildLabel(WizardStep step, int n) {
    final done = n < currentStep;
    final active = n == currentStep;
    final color = active
        ? AppColors.white
        : done
        ? AppColors.neutral300
        : AppColors.neutral500;
    final showSoon = !active && !done && !step.implemented;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          step.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        if (showSoon) ...[
          const SizedBox(width: 4),
          Text(
            '(soon)',
            style: TextStyle(fontSize: 12, color: AppColors.neutral600),
          ),
        ],
      ],
    );
  }

  /// 1px-high connector after step n: navy-700 when that step is done,
  /// navy-800 otherwise.
  Widget _buildConnector(int n, double width) {
    final done = n < currentStep;
    return Container(
      width: width,
      height: 1,
      color: done ? AppColors.navy700 : AppColors.navy800,
    );
  }
}

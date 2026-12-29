import 'package:material_ui/material_ui.dart';

/// Shared Back/Next bar for the wizard steps — outlined Back on the
/// left, filled Next on the right (spinner while submitting).
/// Extracted from the step pages to keep them under the 300-line
/// limit (Rule 3).
class WizardNavBar extends StatelessWidget {
  const WizardNavBar({
    super.key,
    required this.onBack,
    required this.onNext,
    this.submitting = false,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: submitting ? null : onNext,
            child: submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Next'),
          ),
        ),
      ],
    );
  }
}

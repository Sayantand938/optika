import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

/// Prescription summary card for the order preview — stock M3 Card,
/// one compact line per eye plus the shared add. Near SPH is derived
/// (distance SPH + add) exactly like the engine's [Prescription], never
/// stored separately.
///
/// Owner-reported gap: the preview never displayed the prescription,
/// which made saved drafts look like only step 1 was saved (the data
/// was always stored and already rendered in the PDF).
class PrescriptionCard extends StatelessWidget {
  const PrescriptionCard({super.key, required this.rx});

  final Prescription rx;

  static String _num(double v) => v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    Widget eyeLine(String title, double sph, double cyl, int axis, double near) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: muted),
          const SizedBox(height: 2),
          Text(
            'SPH ${_num(sph)}   CYL ${_num(cyl)}   AXIS $axis   '
            'Near ${_num(near)}',
            style: text.bodyMedium,
          ),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prescription', style: text.labelLarge),
            const SizedBox(height: 8),
            eyeLine('Right eye (OD)', rx.odSph, rx.odCyl, rx.odAxis,
                rx.odNearSph),
            const SizedBox(height: 8),
            eyeLine('Left eye (OS)', rx.osSph, rx.osCyl, rx.osAxis,
                rx.osNearSph),
            const SizedBox(height: 8),
            Text('Add ${_num(rx.add)}', style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}

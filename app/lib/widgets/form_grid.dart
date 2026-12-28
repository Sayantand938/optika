import 'package:material_ui/material_ui.dart';

/// Two-column form grid — ports the React
/// `grid grid-cols-1 md:grid-cols-2 gap-4` form layout.
/// Fields marked fullWidth span both columns; the grid collapses to a
/// single column below 600px. Gap is 16px, matching Tailwind gap-4.
class FormGrid extends StatelessWidget {
  final List<({Widget child, bool fullWidth})> fields;

  const FormGrid({super.key, required this.fields});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: f.child,
                ),
            ],
          );
        }
        final children = <Widget>[];
        var i = 0;
        while (i < fields.length) {
          final field = fields[i];
          if (field.fullWidth) {
            children.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: field.child,
              ),
            );
            i += 1;
          } else if (i + 1 < fields.length && !fields[i + 1].fullWidth) {
            children.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: field.child),
                    const SizedBox(width: 16),
                    Expanded(child: fields[i + 1].child),
                  ],
                ),
              ),
            );
            i += 2;
          } else {
            children.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(children: [Expanded(child: field.child)]),
              ),
            );
            i += 1;
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      },
    );
  }
}

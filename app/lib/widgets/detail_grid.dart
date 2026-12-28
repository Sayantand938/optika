import 'package:material_ui/material_ui.dart';

import 'detail_row.dart';

/// Two-column grid of [DetailRow]s — ports the React
/// `grid grid-cols-1 md:grid-cols-2 gap-x-8` preview layout.
/// Rows marked fullWidth span both columns; the grid collapses to a
/// single column below 600px.
class DetailGrid extends StatelessWidget {
  final List<DetailRow> rows;

  const DetailGrid({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        }
        final children = <Widget>[];
        var i = 0;
        while (i < rows.length) {
          final row = rows[i];
          if (row.fullWidth) {
            children.add(row);
            i += 1;
          } else if (i + 1 < rows.length && !rows[i + 1].fullWidth) {
            children.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: row),
                  const SizedBox(width: 32),
                  Expanded(child: rows[i + 1]),
                ],
              ),
            );
            i += 2;
          } else {
            children.add(Row(children: [Expanded(child: row)]));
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

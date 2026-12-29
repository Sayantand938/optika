import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/data/mock_consultants.dart';
import 'package:app/providers/consultants_provider.dart';
import 'package:app/repositories/in_memory_consultant_repository.dart';
import 'package:app/screens/consultant_form_page.dart';

/// [InMemoryConsultantRepository] whose `update` hangs until the test
/// completes it — simulates a slow network save so the form can be
/// popped while the save is still in flight.
class _SlowUpdateRepo extends InMemoryConsultantRepository {
  _SlowUpdateRepo() : super(seed: mockConsultants);

  final updateStarted = Completer<void>();
  final allowUpdate = Completer<Consultant>();

  @override
  Future<Consultant> update(String id, ConsultantDraft draft) {
    if (!updateStarted.isCompleted) updateStarted.complete();
    return allowUpdate.future;
  }
}

void main() {
  testWidgets('save finishing after the form is popped does not crash', (
    WidgetTester tester,
  ) async {
    final repo = _SlowUpdateRepo();
    var doneCalls = 0;
    var showForm = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [consultantRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => showForm
                  ? ConsultantFormPage(
                      editId: 'dr1',
                      onDone: () => setState(() {
                        showForm = false;
                        doneCalls++;
                      }),
                    )
                  : const SizedBox(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(); // list loads; edit form prefilled

    // Tap Save — the repository update hangs in flight.
    await tester.tap(find.text('Save Changes'));
    await tester.pump();
    expect(
      repo.updateStarted.isCompleted,
      isTrue,
      reason: 'save never reached the repository',
    );

    // User navigates away (Cancel) while the save is still running.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(doneCalls, 1); // the Cancel navigation itself

    // The slow save now completes against a defunct State. The old
    // `context.mounted` check threw here (State.context asserts when
    // defunct); the fix guards with State.mounted instead.
    repo.allowUpdate.complete(mockConsultants.first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(doneCalls, 1); // save completion must not call onDone again
  });
}

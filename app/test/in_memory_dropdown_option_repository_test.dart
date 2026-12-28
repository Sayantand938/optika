import 'package:app/repositories/in_memory_dropdown_option_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests for the in-memory DropdownOptionRepository (the config-free
/// fallback lane): seeded defaults, add/rename/delete semantics and
/// the error contract shared with the Supabase implementation.
void main() {
  late InMemoryDropdownOptionRepository repo;

  setUp(() {
    repo = InMemoryDropdownOptionRepository();
  });

  test('lists the catalog defaults for all 14 keys', () async {
    final labels = await repo.listLabels();
    expect(labels.length, 14);
    expect(labels['salutation'], ['Mr.', 'Ms.', 'Mrs.', 'Dr.']);
    expect(labels['payment_method'], ['cash', 'upi', 'card']);
  });

  test('addOption appends and rejects duplicates', () async {
    await repo.addOption('gender', 'Non-binary');
    final labels = await repo.listLabels();
    expect(labels['gender'], contains('Non-binary'));
    expect(
      () => repo.addOption('gender', 'Non-binary'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('addOption rejects unknown keys and invalid labels', () async {
    expect(
      () => repo.addOption('nope', 'X'),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => repo.addOption('gender', '  '),
      throwsA(isA<ValidationException>()),
    );
  });

  test('renameOption renames in place and reports zero cascades', () async {
    final updated = await repo.renameOption('role', 'Optometrist', 'Optician');
    expect(updated, 0);
    final labels = await repo.listLabels();
    expect(labels['role'], contains('Optician'));
    expect(labels['role'], isNot(contains('Optometrist')));
    // Order is preserved (rename in place, not append).
    expect(labels['role']!.first, 'Optician');
  });

  test('renameOption rejects missing options and duplicate labels', () async {
    expect(
      () => repo.renameOption('role', 'Surgeon', 'X'),
      throwsA(isA<NotFoundException>()),
    );
    expect(
      () => repo.renameOption('role', 'Optometrist', 'Ophthalmologist'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('optionUsage is always empty in the in-memory lane', () async {
    expect(await repo.optionUsage('gender', 'Male'), isEmpty);
  });

  test('deleteOption removes and rejects missing options', () async {
    await repo.deleteOption('lens_coating', 'Green');
    final labels = await repo.listLabels();
    expect(labels['lens_coating'], ['Blue']);
    expect(
      () => repo.deleteOption('lens_coating', 'Green'),
      throwsA(isA<NotFoundException>()),
    );
  });
}

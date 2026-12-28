import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// In-memory fake proving the repository interfaces are implementable
/// and defining the behavioral contract all implementations must follow.
class FakeCustomerRepository implements CustomerRepository {
  final _store = <String, Customer>{};
  var _nextId = 1;

  @override
  Future<List<Customer>> list({String? search}) async {
    final all = _store.values.toList();
    if (search == null || search.trim().isEmpty) return all;
    final q = search.toLowerCase();
    return all
        .where((c) =>
            c.fullName.toLowerCase().contains(q) ||
            c.phone1.contains(q) ||
            (c.email?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  @override
  Future<Customer?> getById(String id) async => _store[id];

  @override
  Future<Customer> create(CustomerDraft draft) async {
    draft.validate();
    final customer = Customer(
      id: 'c${_nextId++}',
      salutation: draft.salutation,
      firstName: draft.firstName,
      lastName: draft.lastName,
      gender: draft.gender,
      ageGroup: draft.ageGroup,
      phone1: draft.phone1,
      phone2: draft.phone2,
      email: draft.email,
      address: draft.address,
    );
    _store[customer.id] = customer;
    return customer;
  }

  @override
  Future<Customer> update(String id, CustomerDraft draft) async {
    if (!_store.containsKey(id)) {
      throw NotFoundException('Customer not found: $id');
    }
    draft.validate();
    final customer = Customer(
      id: id,
      salutation: draft.salutation,
      firstName: draft.firstName,
      lastName: draft.lastName,
      gender: draft.gender,
      ageGroup: draft.ageGroup,
      phone1: draft.phone1,
      phone2: draft.phone2,
      email: draft.email,
      address: draft.address,
    );
    _store[id] = customer;
    return customer;
  }

  @override
  Future<void> delete(String id) async {
    if (_store.remove(id) == null) {
      throw NotFoundException('Customer not found: $id');
    }
  }
}

CustomerDraft _draft(String firstName) => CustomerDraft(
      salutation: Salutation.mr,
      firstName: firstName,
      lastName: 'Kumar',
      gender: Gender.male,
      ageGroup: AgeGroup.adult,
      phone1: '+91 90000 00000',
    );

void main() {
  late FakeCustomerRepository repo;

  setUp(() => repo = FakeCustomerRepository());

  test('create assigns an id and persists', () async {
    final created = await repo.create(_draft('Rajesh'));
    expect(created.id, isNotEmpty);
    expect((await repo.getById(created.id))?.firstName, 'Rajesh');
  });

  test('create validates the draft', () async {
    final bad = CustomerDraft(
      salutation: Salutation.mr,
      firstName: '',
      lastName: 'Kumar',
      gender: Gender.male,
      ageGroup: AgeGroup.adult,
      phone1: '',
    );
    expect(repo.create(bad), throwsA(isA<ValidationException>()));
  });

  test('list filters by search term', () async {
    await repo.create(_draft('Rajesh'));
    await repo.create(_draft('Priya'));
    final results = await repo.list(search: 'raj');
    expect(results.length, 1);
    expect(results.first.firstName, 'Rajesh');
  });

  test('update replaces an existing record', () async {
    final created = await repo.create(_draft('Rajesh'));
    final updated = await repo.update(created.id, _draft('Ramesh'));
    expect(updated.firstName, 'Ramesh');
    expect(updated.id, created.id);
  });

  test('update throws NotFoundException for unknown id', () async {
    expect(repo.update('nope', _draft('X')), throwsA(isA<NotFoundException>()));
  });

  test('delete removes the record', () async {
    final created = await repo.create(_draft('Rajesh'));
    await repo.delete(created.id);
    expect(await repo.getById(created.id), isNull);
  });

  test('delete throws NotFoundException for unknown id', () async {
    expect(repo.delete('nope'), throwsA(isA<NotFoundException>()));
  });
}

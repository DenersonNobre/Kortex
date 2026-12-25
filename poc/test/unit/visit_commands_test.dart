import 'package:flutter_test/flutter_test.dart';
import 'package:poc/core/core.dart';
import 'package:poc/modules/clients/data/client_store.dart';
import 'package:poc/modules/clients/domain/client.dart';
import 'package:poc/modules/clients/domain/client_failures.dart';
import 'package:poc/modules/session/data/session_provider.dart';
import 'package:poc/modules/session/domain/session.dart';
import 'package:poc/modules/visits/data/visit_store.dart';
import 'package:poc/modules/visits/domain/entities/checklist_item.dart';
import 'package:poc/modules/visits/domain/failures/visit_failures.dart';
import 'package:poc/modules/visits/domain/value_objects/visit_status.dart';
import 'package:poc/modules/visits/features/presentation/edit_visits/visit_edit_usecases.dart';
import 'package:poc/modules/visits/features/presentation/list_visits/visits_list_usecases.dart';

/// Desembrulha um `Ok` (falha o teste se for `Fail`).
T _ok<T>(AppResult<T> result) {
  expect(result, isA<Success<T, AppFailure>>());
  return (result as Success<T, AppFailure>).value;
}

/// Codigo de um `Fail` (falha o teste se for `Ok`).
String _code<T>(AppResult<T> result) {
  expect(result, isA<Failure<T, AppFailure>>());
  return (result as Failure<T, AppFailure>).code;
}

/// Usuario de sessao valido.
SessionUser _user(String name) =>
    _ok(SessionUser.create(name: name, specialty: 'Rede'));

/// Monta as fachadas sobre stores em memoria (sem latencia).
({VisitEditUseCases edit, VisitsListUseCases list}) _useCases({
  InMemoryVisitStore? visits,
  InMemoryClientStore? clients,
  SessionUser? user,
}) {
  final visitStore = visits ?? InMemoryVisitStore(latency: Duration.zero);
  final clientStore = clients ?? InMemoryClientStore(latency: Duration.zero);
  final session = InMemorySessionProvider(currentUser: user ?? _user('Ana'));
  return (
    edit: VisitEditUseCases(
      now: () => DateTime(2026, 11, 20, 9, 0),
      visits: visitStore,
      clients: clientStore,
      session: session,
    ),
    list: VisitsListUseCases(visits: visitStore, clients: clientStore),
  );
}

/// Cria um cliente valido.
Future<Client> _client(InMemoryClientStore store) async =>
    store.save(_ok(Client.create(name: 'Cliente', phone: '11988887777')));

void main() {
  group('IVisitUseCases (agendamento)', () {
    test('agenda visita no nome do usuario da sessao', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);

      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca do roteador',
          clientId: client.id,
        ),
      );

      expect(visit.id, isNonZero);
      expect(visit.status, EVisitStatus.scheduled);
      expect(visit.technicianName, 'Ana');
      expect((await visits.listVisits()), hasLength(1));
    });

    test('cada sessao atribui a visita ao seu proprio tecnico', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final ana = _useCases(
        visits: visits,
        clients: clients,
        user: _user('Ana'),
      );
      final bruno = _useCases(
        visits: visits,
        clients: clients,
        user: _user('Bruno'),
      );

      final first = _ok(
        await ana.edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Visita da Ana',
          clientId: client.id,
        ),
      );
      final second = _ok(
        await bruno.edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 11),
          title: 'Visita do Bruno',
          clientId: client.id,
        ),
      );

      expect(first.technicianName, 'Ana');
      expect(second.technicianName, 'Bruno');
      expect((await ana.list.listVisits()).map((row) => row.technicianName), [
        'Ana',
        'Bruno',
      ]);
    });

    test('agenda com cliente inexistente falha sem criar visita', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final (:edit, :list) = _useCases(visits: visits);

      final result = await edit.scheduleVisit(
        scheduledAt: DateTime(2026, 11, 21, 10),
        title: 'Troca',
        clientId: 99,
      );

      expect(_code(result), ClientFailureCodes.notFound);
      expect(await visits.listVisits(), isEmpty);
    });

    test('titulo vazio falha antes de tocar no repositorio', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final (:edit, :list) = _useCases(visits: visits);

      final result = await edit.scheduleVisit(
        scheduledAt: DateTime(2026, 11, 21, 10),
        title: '   ',
        clientId: 1,
      );

      expect(_code(result), VisitFailureCodes.titleEmpty);
      expect(await visits.listVisits(), isEmpty);
    });
  });

  group('IVisitUseCases (ciclo da visita)', () {
    test('inicia visita agendada', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca',
          clientId: client.id,
        ),
      );

      final started = _ok(await edit.startVisit(visit.id));

      expect(started.status, EVisitStatus.inProgress);
    });

    test('iniciar visita ja iniciada falha e mantem o status', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca',
          clientId: client.id,
        ),
      );
      _ok(await edit.startVisit(visit.id));

      final result = await edit.startVisit(visit.id);

      expect(_code(result), VisitFailureCodes.visitAlreadyStarted);
      final stored = await visits.findVisitById(visit.id);
      expect(stored?.status, EVisitStatus.inProgress);
    });

    test('conclui visita em andamento e marca o checklist', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca',
          clientId: client.id,
          checklist: [_ok(ChecklistItem.create(description: 'Testar sinal'))],
        ),
      );
      _ok(await edit.startVisit(visit.id));

      final completed = _ok(await edit.completeVisit(visit.id));

      expect(completed.status, EVisitStatus.completed);
      expect(completed.checklist.every((item) => item.done), isTrue);
    });

    test('concluir visita agendada falha e mantem o status', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca',
          clientId: client.id,
        ),
      );

      final result = await edit.completeVisit(visit.id);

      expect(_code(result), VisitFailureCodes.visitNotInProgress);
      final stored = await visits.findVisitById(visit.id);
      expect(stored?.status, EVisitStatus.scheduled);
    });

    test('marca item do checklist', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final visit = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca',
          clientId: client.id,
          checklist: [_ok(ChecklistItem.create(description: 'Testar sinal'))],
        ),
      );
      _ok(await edit.startVisit(visit.id));

      final toggled = _ok(await edit.toggleChecklistItem(visit.id, 0));

      expect(toggled.checklist.first.done, isTrue);
      expect(toggled.progress, 1);
    });

    test('visita inexistente falha em qualquer comando', () async {
      final (:edit, :list) = _useCases();

      expect(_code(await edit.startVisit(99)), VisitFailureCodes.visitNotFound);
      expect(
        _code(await edit.completeVisit(99)),
        VisitFailureCodes.visitNotFound,
      );
      expect(
        _code(await edit.toggleChecklistItem(99, 0)),
        VisitFailureCodes.visitNotFound,
      );
    });
  });

  group('IVisitUseCases (queries com join)', () {
    test('listagem resolve nome do cliente, do tecnico e progresso', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Troca do roteador',
          clientId: client.id,
          checklist: [
            _ok(ChecklistItem.create(description: 'A')),
            _ok(ChecklistItem.create(description: 'B')),
          ],
        ),
      );

      final rows = await list.listVisits();

      expect(rows, hasLength(1));
      expect(rows.single.clientName, 'Cliente');
      expect(rows.single.technicianName, 'Ana');
      expect(rows.single.title, 'Troca do roteador');
      expect(rows.single.progress, 0);
    });

    test('filtro por status devolve apenas as visitas do status', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      final scheduled = _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'A',
          clientId: client.id,
        ),
      );
      _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'B',
          clientId: client.id,
        ),
      );
      _ok(await edit.startVisit(scheduled.id));

      final scheduledOnly = await list.listVisits(
        status: EVisitStatus.scheduled,
      );
      final inProgress = await list.listVisits(status: EVisitStatus.inProgress);

      expect(scheduledOnly.map((v) => v.title), ['B']);
      expect(inProgress.map((v) => v.title), ['A']);
    });

    test('filtro por dia devolve apenas as visitas daquele dia', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final clients = InMemoryClientStore(latency: Duration.zero);
      final client = await _client(clients);
      final (:edit, :list) = _useCases(visits: visits, clients: clients);
      _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 21, 10),
          title: 'Dia 21',
          clientId: client.id,
        ),
      );
      _ok(
        await edit.scheduleVisit(
          scheduledAt: DateTime(2026, 11, 22, 10),
          title: 'Dia 22',
          clientId: client.id,
        ),
      );

      final day = await list.listVisits(day: DateTime(2026, 11, 22));

      expect(day.map((v) => v.title), ['Dia 22']);
    });

    test('lista clientes para o formulario', () async {
      final clients = InMemoryClientStore(latency: Duration.zero);
      final (:edit, :list) = _useCases(clients: clients);
      await _client(clients);

      expect((await edit.listClients()).single.name, 'Cliente');
    });
  });
}

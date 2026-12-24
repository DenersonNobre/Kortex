import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';
import 'package:poc/modules/clients/data/client_store.dart';
import 'package:poc/modules/clients/domain/client.dart';
import 'package:poc/modules/session/data/session_provider.dart';
import 'package:poc/modules/visits/data/visit_store.dart';
import 'package:poc/modules/visits/features/presentation/edit_visits/visit_edit_controller.dart';
import 'package:poc/modules/visits/features/presentation/edit_visits/visit_edit_usecases.dart';
import 'package:poc/modules/visits/features/presentation/list_visits/visits_controller.dart';
import 'package:poc/modules/visits/features/presentation/list_visits/visits_list_usecases.dart';

import '../support/controller_lifecycle.dart';

/// Desembrulha um `Ok` (falha o teste se for `Fail`).
T _ok<T>(AppResult<T> result) {
  expect(result, isA<Success<T, AppFailure>>());
  return (result as Success<T, AppFailure>).value;
}

/// Fachada sobre stores em memoria (sem latencia, para teste).
VisitsListUseCases _listUseCases({
  InMemoryVisitStore? visits,
  InMemoryClientStore? clients,
}) => VisitsListUseCases(
  visits: visits ?? InMemoryVisitStore(latency: Duration.zero),
  clients: clients ?? InMemoryClientStore(latency: Duration.zero),
);

VisitEditUseCases _editUseCases({
  InMemoryVisitStore? visits,
  InMemoryClientStore? clients,
}) => VisitEditUseCases(
  visits: visits ?? InMemoryVisitStore(latency: Duration.zero),
  clients: clients ?? InMemoryClientStore(latency: Duration.zero),
  session: InMemorySessionProvider.demo(),
);

/// Controllers com o cliente de demonstracao ja' cadastrado.
({VisitsController list, VisitEditController edit}) _controllersWithClient() {
  final clients = InMemoryClientStore(latency: Duration.zero, seedDemo: true);
  final visits = InMemoryVisitStore(latency: Duration.zero);
  final list = track(
    VisitsController(_listUseCases(visits: visits, clients: clients)),
  );
  final edit = track(
    VisitEditController(
      _editUseCases(visits: visits, clients: clients),
      onChanged: list.refresh,
    ),
  );
  return (list: list, edit: edit);
}

void main() {
  group('VisitsController', () {
    test('carrega a lista no refresh e expõe isLoading', () async {
      final controller = track(VisitsController(_listUseCases()));

      expect(controller.visits.state.value.isLoading, isTrue);

      await controller.refresh();

      expect(controller.visits.state.value, isA<KortexAsyncData>());
      expect(controller.visits.state.value.valueOrNull, isEmpty);
      controller.dispose();
    });

    test('agenda visita no nome do tecnico da sessao', () async {
      final (:list, :edit) = _controllersWithClient();
      expect(edit.clients.value, isEmpty);

      await edit.loadClients();
      expect(edit.clients.value, hasLength(1));
      expect(edit.technicianName, 'Técnico Demo');

      final scheduled = await edit.scheduleVisit('Troca do roteador');
      expect(scheduled, isTrue);

      final rows = list.visits.state.value.valueOrNull;
      expect(rows, hasLength(1));
      expect(rows!.single.clientName, 'Cliente Demo');
      expect(rows.single.technicianName, 'Técnico Demo');
      edit.dispose();
      list.dispose();
    });

    test('agenda para o cliente escolhido', () async {
      final clients = InMemoryClientStore(
        latency: Duration.zero,
        seedDemo: true,
      );
      final extra = await clients.save(
        _ok(Client.create(name: 'Segundo', phone: '11977776666')),
      );
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final list = track(
        VisitsController(_listUseCases(visits: visits, clients: clients)),
      );
      final edit = track(
        VisitEditController(
          _editUseCases(visits: visits, clients: clients),
          onChanged: list.refresh,
        ),
      );
      await edit.loadClients();

      final scheduled = await edit.scheduleVisit(
        'Visita do segundo cliente',
        clientId: extra.id,
      );

      expect(scheduled, isTrue);
      expect(
        list.visits.state.value.valueOrNull!.single.clientName,
        'Segundo',
      );
      edit.dispose();
      list.dispose();
    });

    test('sem cliente cadastrado publica erro e nao agenda', () async {
      final clients = InMemoryClientStore(latency: Duration.zero);
      final visits = InMemoryVisitStore(latency: Duration.zero);
      final list = track(
        VisitsController(_listUseCases(visits: visits, clients: clients)),
      );
      final edit = track(
        VisitEditController(
          _editUseCases(visits: visits, clients: clients),
          onChanged: list.refresh,
        ),
      );
      await edit.loadClients();

      final scheduled = await edit.scheduleVisit('Troca');

      expect(scheduled, isFalse);
      expect(edit.error.value, isNotEmpty);
      list.dispose();
      edit.dispose();
    });

    test('falha de negocio vira mensagem de erro', () async {
      final (:list, :edit) = _controllersWithClient();
      await edit.loadClients();

      final created = await edit.scheduleVisit('   ');

      expect(created, isFalse);
      expect(edit.error.value, isNotEmpty);
      edit.dispose();
      list.dispose();
    });

    test('inicia visita e atualiza o status na lista', () async {
      final (:list, :edit) = _controllersWithClient();
      await edit.loadClients();
      await edit.scheduleVisit('Troca');
      final visitId = list.visits.state.value.valueOrNull!.single.id;

      final started = await edit.startVisit(visitId);

      expect(started, isTrue);
      expect(
        list.visits.state.value.valueOrNull!.single.status,
        'in_progress',
      );
      edit.dispose();
      list.dispose();
    });

    test('filtro por status recarrega a lista', () async {
      final controller = track(VisitsController(_listUseCases()));
      await controller.refresh();

      await controller.applyStatusFilter('in_progress');

      expect(controller.statusFilter.value, 'in_progress');
      expect(controller.visits.state.value.valueOrNull, isEmpty);
      controller.dispose();
    });

    test('erro de infraestrutura vira KortexAsyncError na lista', () async {
      final visits = InMemoryVisitStore(latency: Duration.zero)
        ..failNext = true;
      final controller = track(
        VisitsController(_listUseCases(visits: visits)),
      );

      await controller.refresh();

      expect(controller.visits.state.value, isA<KortexAsyncError>());
      controller.dispose();
    });
  });
}

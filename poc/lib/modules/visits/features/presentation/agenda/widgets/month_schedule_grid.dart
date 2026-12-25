import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../../../dtos/visit_row.dart';
import '../agenda_controller.dart';
import 'day_schedule_card.dart';

class MonthScheduleGrid extends StatelessWidget {
  final AgendaController controller;
  const MonthScheduleGrid({super.key, required this.controller});

  static const _monthNames = [
    'Janeiro',
    'Fevereiro',
    'Marco',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, child) {
        final month = controller.focusedMonth.value;
        final selected = controller.selectedDay.value;
        final today = controller.today;
        final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
        final scheme = Theme.of(context).colorScheme;
        final grouped = switch (controller.monthVisits.state.value) {
          KortexAsyncData<Map<int, List<VisitRow>>>(value: final map) => map,
          _ => const <int, List<VisitRow>>{},
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    key: const Key('agenda-prev-month'),
                    tooltip: 'Mes anterior',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: controller.previousMonth,
                  ),
                  Text(
                    '${_monthNames[month.month - 1]} ${month.year}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    key: const Key('agenda-next-month'),
                    tooltip: 'Proximo mes',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: controller.nextMonth,
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.92,
                ),
                itemCount: daysInMonth,
                itemBuilder: (context, index) {
                  final day = DateTime(month.year, month.month, index + 1);
                  final dayVisits = grouped[day.day] ?? const <VisitRow>[];
                  return DayScheduleCard(
                    day: day,
                    scheme: scheme,
                    visits: dayVisits,
                    isToday: DateUtils.isSameDay(day, today),
                    isSelected: DateUtils.isSameDay(day, selected),
                    onTap: () => controller.selectDay(day),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

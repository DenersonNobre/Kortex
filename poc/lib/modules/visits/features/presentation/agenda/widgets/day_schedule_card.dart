import 'package:flutter/material.dart';

import '../../../dtos/visit_row.dart';

class DayScheduleCard extends StatelessWidget {
  const DayScheduleCard({
    super.key,
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.visits,
    required this.scheme,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final List<VisitRow> visits;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasVisits = visits.isNotEmpty;

    final cardColor = hasVisits
        ? scheme.tertiaryContainer.withValues(alpha: 0.45)
        : isToday
        ? scheme.primaryContainer.withValues(alpha: 0.35)
        : null;

    return Card(
      key: Key('agenda-day-${day.day}'),
      elevation: hasVisits ? 3 : 0.5,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          width: hasVisits || isToday ? 1.5 : 0.8,
          color: hasVisits
              ? scheme.tertiary
              : isToday
              ? scheme.primary
              : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DayHeader(
              day: day,
              isToday: isToday,
              isSelected: isSelected,
              visits: visits,
              scheme: scheme,
              onTap: onTap,
            ),
            Expanded(
              child: _DayVisitsPreview(
                visits: visits,
                hasVisits: hasVisits,
                scheme: scheme,
              ),
            ),
            _DayFooter(
              day: day,
              hasVisits: hasVisits,
              visitsCount: visits.length,
              isToday: isToday,
              scheme: scheme,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final List<VisitRow> visits;
  final ColorScheme scheme;
  final VoidCallback onTap;

  const _DayHeader({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.visits,
    required this.scheme,
    required this.onTap,
  });

  static const _weekdays = [
    'Seg',
    'Ter',
    'Qua',
    'Qui',
    'Sex',
    'Sab',
    'Dom',
  ];

  @override
  Widget build(BuildContext context) {
    final hasVisits = visits.isNotEmpty;
    final headerColor = hasVisits
        ? scheme.tertiary
        : isToday
        ? scheme.primary
        : isSelected
        ? scheme.secondary
        : scheme.surfaceContainerHighest;
    final headerTextColor = hasVisits
        ? scheme.onTertiary
        : isToday
        ? scheme.onPrimary
        : isSelected
        ? scheme.onSecondary
        : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: headerColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${day.day} • ${_weekdays[day.weekday - 1]}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: headerTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          Icon(
            hasVisits
                ? Icons.event_available
                : isToday
                ? Icons.today
                : Icons.calendar_today_outlined,
            size: 14,
            color: headerTextColor,
          ),
        ],
      ),
    );
  }
}

class _DayVisitsPreview extends StatelessWidget {
  final bool hasVisits;
  final List<VisitRow> visits;
  final ColorScheme scheme;

  const _DayVisitsPreview({
    required this.visits,
    required this.hasVisits,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: hasVisits
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final row in visits.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      spacing: 4,
                      children: [
                        Icon(
                          Icons.build_circle_outlined,
                          size: 12,
                          color: scheme.tertiary,
                        ),
                        Expanded(
                          child: Text(
                            row.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          : Center(
              child: Icon(
                Icons.event_busy_outlined,
                color: scheme.outlineVariant,
                size: 18,
              ),
            ),
    );
  }
}

class _DayFooter extends StatelessWidget {
  final DateTime day;
  final bool hasVisits;
  final int visitsCount;
  final bool isToday;
  final ColorScheme scheme;

  const _DayFooter({
    required this.day,
    required this.hasVisits,
    required this.visitsCount,
    required this.isToday,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      color: hasVisits
          ? scheme.tertiary.withValues(alpha: 0.14)
          : scheme.surfaceContainerLow,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            hasVisits
                ? Icons.assignment_turned_in_outlined
                : Icons.remove_circle_outline,
            size: 12,
            color: hasVisits ? scheme.tertiary : scheme.outline,
          ),
          Text(
            hasVisits ? '$visitsCount ativ.' : 'Livre',
            key: hasVisits ? Key('agenda-day-badge-${day.day}') : null,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: hasVisits ? scheme.tertiary : scheme.outline,
              fontWeight: hasVisits ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

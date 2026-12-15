import 'package:flutter/material.dart';

import '../common/dates.dart';

/// From and To date buttons; the range never runs backwards or past
/// today.
class DateRangeBar extends StatelessWidget {
  const DateRangeBar({
    super.key,
    required this.keyPrefix,
    required this.from,
    required this.to,
    required this.today,
    required this.onChanged,
  });

  final String keyPrefix;
  final DateTime from;
  final DateTime to;
  final DateTime today;
  final void Function(DateTime from, DateTime to) onChanged;

  Future<void> _pick(BuildContext context, bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDate: isFrom ? from : to,
      helpText: isFrom ? 'From' : 'To',
    );
    if (picked == null) return;
    if (isFrom) {
      onChanged(picked, picked.isAfter(to) ? picked : to);
    } else {
      onChanged(picked.isBefore(from) ? picked : from, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          key: Key('$keyPrefix.from'),
          onPressed: () => _pick(context, true),
          icon: const Icon(Icons.calendar_today_outlined, size: 16),
          label: Text('From ${isoDate(from)}'),
        ),
        OutlinedButton.icon(
          key: Key('$keyPrefix.to'),
          onPressed: () => _pick(context, false),
          icon: const Icon(Icons.calendar_today_outlined, size: 16),
          label: Text('To ${isoDate(to)}'),
        ),
      ],
    );
  }
}

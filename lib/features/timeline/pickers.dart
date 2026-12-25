import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../creatures/critter.dart';

/// Touch a creature to choose its category.
class CreatureGrid extends StatelessWidget {
  const CreatureGrid({super.key, required this.categories, required this.onPick, this.chosen, this.size = 58});

  final List<Category> categories;
  final int? chosen;
  final ValueChanged<Category> onPick;
  final double size;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = (box.maxWidth / (size + 24)).floor().clamp(3, 7);
      final w = box.maxWidth / columns;
      return Wrap(
        children: [
          for (final c in categories)
            SizedBox(
              width: w,
              child: Press(
                label: '${c.name}, ${c.creatureName}',
                selected: chosen == c.id,
                onTap: () => onPick(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.all(3),
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                  decoration: BoxDecoration(
                    color: chosen == c.id ? Color.lerp(Color(c.colour), Tint.paper, .72) : null,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(width: 2, color: chosen == c.id ? Tint.ink : Colors.transparent),
                  ),
                  child: Column(
                    children: [
                      Face(Critter.of(c), size: size),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 32 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
                        child: Center(
                          child: Text(
                            c.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                            style: Type.body(12, weight: 700).copyWith(height: 1.15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

Future<DateTime?> pickDate(BuildContext context, DateTime from, {DateTime? last, DateTime? first, bool years = false}) => showDatePicker(
  context: context,
  initialDate: from,
  firstDate: first ?? DateTime(2000),
  lastDate: last ?? DateTime.now(),
  initialDatePickerMode: years ? DatePickerMode.year : DatePickerMode.day,
  builder: _calendar,
);

Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay from) => showTimePicker(context: context, initialTime: from, builder: _calendar);

Widget _calendar(BuildContext context, Widget? child) => Theme(
  data: Theme.of(context).copyWith(
    colorScheme: Theme.of(context).colorScheme.copyWith(primary: Tint.ink, onPrimary: Tint.paper, surface: Tint.paper, primaryContainer: Tint.gold, onPrimaryContainer: Tint.ink),
  ),
  child: child!,
);

String dayWord(int day, int today, DateTime date) => switch (today - day) {
  0 => 'Today',
  1 => 'Yesterday',
  _ => '${const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1]}, ${shortDate(date)}${today - day > 330 ? ' ${date.year}' : ''}',
};

import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/todo_form.dart';
import '../shared/home_place.dart';
import '../shared/household_builder.dart';
import 'timeline_list.dart';

class const TimelinePage() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => EScaffoldShell(
    appBar: EAppHeader(
      title: 'Timeline',
      actions: [
        IconButton(
          tooltip: 'New todo',
          icon: const Icon(Icons.add),
          onPressed: () =>
              HomeNavigation.openForm<void>(context, const TodoForm()),
        ),
      ],
    ),
    body: HouseholdBuilder(
      builder: (context, household, today) =>
          TimelineList(household: household, today: today),
    ),
  );
}

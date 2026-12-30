import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/business.dart';
import '../forms/business_form.dart';
import '../shared/home_place.dart';
import '../shared/household_builder.dart';
import 'businesses_list.dart';

class const BusinessesPage() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => EScaffoldShell(
    appBar: EAppHeader(
      title: 'Businesses',
      actions: [
        IconButton(
          tooltip: 'New business',
          icon: const Icon(Icons.add),
          onPressed: () => HomeNavigation.openForm<Business>(
            context,
            const BusinessForm(),
          ),
        ),
      ],
    ),
    body: HouseholdBuilder(
      builder: (context, household, today) => household.businesses.isEmpty
          ? const EEmptyState(
              title: 'No businesses yet',
              message:
                  'Save who works on your home. Their visits and estimates '
                  'collect on their page.',
              icon: Icons.storefront_outlined,
            )
          : EPageScrollView(
              selectable: false,
              child: BusinessesList(household: household),
            ),
    ),
  );
}

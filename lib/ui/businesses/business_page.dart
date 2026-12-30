import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/business.dart';
import '../forms/business_form.dart';
import '../shared/home_place.dart';
import '../shared/household_builder.dart';
import 'business_detail.dart';

class const BusinessPage({super.key, required final String businessId})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => HouseholdBuilder(
    builder: (context, household, today) {
      final Business? business = household.businessById(businessId);
      return EScaffoldShell(
        appBar: EAppHeader(
          title: business?.name ?? 'Removed',
          subtitle: business?.area,
          actions: [
            if (business != null)
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => HomeNavigation.openForm<Business>(
                  context,
                  BusinessForm(business: business),
                ),
              ),
          ],
        ),
        body: business == null
            ? const EEmptyState(
                title: 'This business was removed',
                message: 'What it did is still in the timeline.',
              )
            : EPageScrollView(
                child: BusinessDetail(
                  business: business,
                  household: household,
                ),
              ),
      );
    },
  );
}

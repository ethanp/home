import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/business.dart';
import '../../model/thing.dart';
import '../shared/home_place.dart';
import '../shared/household_builder.dart';
import 'business_form.dart';
import 'form_fields.dart';
import 'thing_form.dart';

/// Which business, or [noneLabel]; a new one can be added on the way.
class const BusinessPicker({
  super.key,
  required final String? businessId,
  required final ValueChanged<String?> onChanged,
  required final String noneLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => HouseholdBuilder(
    builder: (context, household, _) => ChoiceChips<String?>(
      choices: [null, ...household.businesses.map((business) => business.id)],
      labelOf: (id) => household.businessById(id)?.name ?? noneLabel,
      selected: businessId,
      onSelected: onChanged,
      trailing: [
        AddChip(
          label: 'Business',
          onActivated: () async {
            final Business? added = await HomeNavigation.openForm<Business>(
              context,
              const BusinessForm(),
            );
            if (added != null) onChanged(added.id);
          },
        ),
      ],
    ),
  );
}

/// Which thing, or the home as a whole; a new one can be added on the way.
class const ThingPicker({
  super.key,
  required final String? thingId,
  required final ValueChanged<String?> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => HouseholdBuilder(
    builder: (context, household, _) => ChoiceChips<String?>(
      choices: [...household.things.map((thing) => thing.id), null],
      labelOf: (id) => household.thingById(id)?.name ?? 'The whole home',
      iconOf: (id) =>
          household.thingById(id)?.icon.glyph ?? Icons.home_outlined,
      selected: thingId,
      onSelected: onChanged,
      trailing: [
        AddChip(
          label: 'New thing',
          onActivated: () async {
            final Thing? added = await HomeNavigation.openForm<Thing>(
              context,
              const ThingForm(),
            );
            if (added != null) onChanged(added.id);
          },
        ),
      ],
    ),
  );
}

/// Dollars, with the sign in front.
class const MoneyField({
  super.key,
  required final TextEditingController controller,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(r'$', style: EText.body.medium.muted),
      ELayout.hSpace.sm,
      Expanded(
        child: ETextField(
          controller: controller,
          hintText: '0',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ),
    ],
  );
}

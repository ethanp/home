import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/business.dart';
import '../../model/home_record.dart';
import '../../model/household.dart';
import '../shared/household_builder.dart';
import 'form_fields.dart';
import 'form_shell.dart';

/// Adds a business, or edits [business]. Closes with the saved [Business].
class const BusinessForm({
  super.key,
  final Business? business,

  /// A thing it works on from the start.
  final String? thingId,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState() extends HomeFormState<BusinessForm> {
  late final TextEditingController _name = textController(
    widget.business?.name,
  );
  late final TextEditingController _area = textController(
    widget.business?.area,
  );
  late final TextEditingController _phone = textController(
    widget.business?.phone,
  );
  late final TextEditingController _address = textController(
    widget.business?.address,
  );
  late final TextEditingController _website = textController(
    widget.business?.website,
  );
  late final List<ThingBusiness> _storedLinks =
      (ref.read(householdProvider).value ?? const Household()).thingBusinesses
          .whereL((link) => link.businessId == widget.business?.id);
  late final Set<String> _thingIds = {
    ?widget.thingId,
    ..._storedLinks.map((link) => link.thingId),
  };

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.business == null ? 'New business' : 'Edit business',
    onDelete: widget.business == null ? null : () => delete(widget.business!),
    onSave: saveWhen(
      _name.filledText != null && _area.filledText != null,
      _save,
    ),
    children: [
      LabeledField(
        label: 'Name',
        child: ETextField(
          controller: _name,
          autofocus: widget.business == null,
        ),
      ),
      LabeledField(
        label: 'What they do',
        child: ETextField(controller: _area, hintText: 'Plumbing'),
      ),
      LabeledField(
        label: 'Phone',
        isOptional: true,
        child: ETextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
        ),
      ),
      LabeledField(
        label: 'Address',
        isOptional: true,
        child: ETextField(controller: _address),
      ),
      LabeledField(
        label: 'Website',
        isOptional: true,
        child: ETextField(
          controller: _website,
          keyboardType: TextInputType.url,
          autocorrect: false,
        ),
      ),
      LabeledField(label: 'Works on', isOptional: true, child: _worksOn()),
    ],
  );

  Widget _worksOn() => HouseholdBuilder(
    builder: (context, household, _) => Wrap(
      spacing: ELayout.spaceSm,
      runSpacing: ELayout.spaceSm,
      children: [
        for (final thing in household.things)
          EFilterChip(
            label: thing.name,
            icon: thing.icon.glyph,
            color: _thingIds.contains(thing.id)
                ? EColors.accentGlow
                : EColors.textTertiary,
            selected: _thingIds.contains(thing.id),
            onActivated: () => setState(() {
              if (!_thingIds.remove(thing.id)) _thingIds.add(thing.id);
            }),
          ),
      ],
    ),
  );

  void _save() {
    final business = Business(
      id: widget.business?.id ?? HomeRecord.newId(),
      name: _name.filledText!,
      area: _area.filledText!,
      phone: _phone.filledText,
      address: _address.filledText,
      website: _website.filledText,
      wouldUseAgain: widget.business?.wouldUseAgain,
    );
    writeAndClose((dao) async {
      for (final link in _storedLinks) {
        if (!_thingIds.contains(link.thingId)) await dao.remove(link);
      }
      await dao.save([
        business,
        for (final thingId in _thingIds)
          ThingBusiness(thingId: thingId, businessId: business.id),
      ]);
    }, result: business);
  }
}

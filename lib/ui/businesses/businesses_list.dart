import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../model/business.dart';
import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../shared/home_place.dart';

/// Businesses under what they do, each with its last contact and a call
/// button.
class const BusinessesList({super.key, required final Household household})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Map<String, List<Business>> byArea = household.businessesByArea;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final area in byArea.keys.toList()..sort()) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ELayout.spaceSm),
            child: Text(area, style: EText.sectionTitle),
          ),
          for (final business in byArea[area]!)
            Padding(
              padding: const EdgeInsets.only(bottom: ELayout.spaceSm),
              child: _row(context, business),
            ),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, Business business) => EListRow(
    onActivated: () => HomeNavigation.show(context, BusinessPlace(business.id)),
    leading: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(business.name, style: EText.label.medium),
        Text(_lastContact(business), style: EText.label.small.muted),
      ],
    ),
    trailing: business.callUri == null
        ? Text('No phone', style: EText.label.small.muted)
        : IconButton(
            tooltip: 'Call ${business.phone}',
            icon: const Icon(Icons.call_outlined),
            color: EColors.accentGlow,
            onPressed: () => launchUrl(business.callUri!),
          ),
  );

  String _lastContact(Business business) {
    final String thingNames = household
        .thingsWorkedOnBy(business.id)
        .mapL((thing) => thing.name)
        .join(', ');
    final event = household
        .pastEventsOf(businessId: business.id)
        .firstOrNull;
    return [
      event == null ? 'No visits yet' : 'Last ${event.day.caption}',
      if (thingNames.isNotEmpty) thingNames,
    ].join(', ');
  }
}

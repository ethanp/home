import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/home_dao.dart';
import '../../data/home_providers.dart';
import '../../model/business.dart';
import '../../model/household.dart';
import '../../model/thing.dart';
import '../../model/timeline_event.dart';
import '../forms/form_fields.dart';
import '../forms/log_entry_form.dart';
import '../forms/note_form.dart';
import '../shared/event_row.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';
import '../shared/note_row.dart';

/// How to reach a business, what it worked on, and what came of it.
class const BusinessDetail({
  super.key,
  required final Business business,
  required final Household household,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _reach(),
      ELayout.vSpace.md,
      _contactDetails(),
      _worksOn(context),
      _visits(context),
      HomeSection(
        title: 'Would I use them again?',
        children: [
          ChoiceChips<WouldUseAgain>(
            choices: WouldUseAgain.values,
            labelOf: (answer) => answer.name.capitalize,
            selected: business.wouldUseAgain,
            onSelected: (answer) => _answer(ref, answer),
          ),
        ],
      ),
      _notes(context),
    ],
  );

  /// Tapping the answer already given takes it back.
  Future<void> _answer(WidgetRef ref, WouldUseAgain answer) async {
    final HomeDao dao = await ref.read(homeDaoProvider.future);
    await dao.save([
      business.withWouldUseAgain(
        answer == business.wouldUseAgain ? null : answer,
      ),
    ]);
  }

  Widget _reach() => Row(
    spacing: ELayout.spaceSm,
    children: [
      _reachButton('Call', Icons.call_outlined, business.callUri),
      _reachButton('Text', Icons.sms_outlined, business.textUri),
      _reachButton('Website', Icons.language, business.websiteUri),
    ],
  );

  Widget _reachButton(String label, IconData icon, Uri? uri) => Expanded(
    child: OutlinedButton(
      onPressed: uri == null ? null : () => launchUrl(uri),
      child: Column(
        children: [Icon(icon, size: ELayout.typeSize(18)), Text(label)],
      ),
    ),
  );

  Widget _contactDetails() => HomeSection(
    title: 'Contact',
    children: [
      _detail('Phone', business.phone),
      _detail('Address', business.address),
      _detail('Website', business.website),
    ],
  );

  Widget _detail(String label, String? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ELayout.spaceXs),
    child: Row(
      children: [
        SizedBox(
          width: ELayout.typeSize(72),
          child: Text(label, style: EText.body.small.muted),
        ),
        Expanded(
          child: Text(
            value ?? 'Not saved',
            style: value == null
                ? EText.body.small.muted
                : EText.body.small.primary,
          ),
        ),
      ],
    ),
  );

  Widget _worksOn(BuildContext context) {
    final List<Thing> things = household.thingsWorkedOnBy(business.id);
    return HomeSection(
      title: 'Works on',
      children: [
        if (things.isEmpty) const SectionHint('No things yet.'),
        Wrap(
          spacing: ELayout.spaceSm,
          runSpacing: ELayout.spaceSm,
          children: [
            for (final thing in things)
              EFilterChip(
                label: thing.name,
                icon: thing.icon.glyph,
                color: EColors.accentGlow,
                selected: false,
                onActivated: () =>
                    HomeNavigation.show(context, ThingPlace(thing.id)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _visits(BuildContext context) {
    final List<TimelineEvent> events = household.pastEventsOf(
      businessId: business.id,
    );
    return HomeSection(
      title: 'Visits and estimates',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        LogEntryForm(businessId: business.id),
      ),
      children: [
        if (events.isEmpty) const SectionHint('None yet.'),
        for (final event in events)
          EventRow(event: event, household: household, showsBusiness: false),
      ],
    );
  }

  Widget _notes(BuildContext context) {
    final notes = household.notesOf(businessId: business.id);
    return HomeSection(
      title: 'Notes',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        NoteForm(businessId: business.id),
      ),
      children: [
        if (notes.isEmpty) const SectionHint('No notes yet.'),
        for (final note in notes) NoteRow(note: note),
      ],
    );
  }
}

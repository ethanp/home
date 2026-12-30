import 'home_record.dart';

enum WouldUseAgain() {
  yes,
  maybe,
  no,
}

/// A company or person who works on the home or its things.
class const Business({
  @override required final String id,
  required final String name,

  /// What they do, which groups the list: `Plumbing`, `Heating and cooling`.
  required final String area,
  final String? phone,
  final String? address,
  final String? website,
  final WouldUseAgain? wouldUseAgain,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => Business(
    id: row['id']! as String,
    name: row['name']! as String,
    area: row['area']! as String,
    phone: row['phone'] as String?,
    address: row['address'] as String?,
    website: row['website'] as String?,
    wouldUseAgain: WouldUseAgain.values
        .where((answer) => answer.name == row['would_use_again'])
        .firstOrNull,
  );

  @override
  HomeTable get table => HomeTable.businesses;

  @override
  Map<String, Object?> get columns => {
    'name': name,
    'area': area,
    'phone': phone,
    'address': address,
    'website': website,
    'would_use_again': wouldUseAgain?.name,
  };

  Uri? get callUri => _dialing('tel');
  Uri? get textUri => _dialing('sms');

  Uri? get websiteUri {
    final String? address = website?.trim();
    if (address == null || address.isEmpty) return null;
    final Uri? uri = Uri.tryParse(
      address.contains('://') ? address : 'https://$address',
    );
    return uri != null && (uri.isScheme('https') || uri.isScheme('http'))
        ? uri
        : null;
  }

  Uri? _dialing(String scheme) {
    final String digits = (phone ?? '').replaceAll(RegExp(r'[^\d+]'), '');
    return digits.isEmpty ? null : Uri(scheme: scheme, path: digits);
  }

  Business withWouldUseAgain(WouldUseAgain? answer) => Business(
    id: id,
    name: name,
    area: area,
    phone: phone,
    address: address,
    website: website,
    wouldUseAgain: answer,
  );
}

/// Says that a business works on a thing, before any visit or estimate does.
class const ThingBusiness({
  required final String thingId,
  required final String businessId,
}) extends HomeRecord {
  factory fromRow(Map<String, Object?> row) => ThingBusiness(
    thingId: row['thing_id']! as String,
    businessId: row['business_id']! as String,
  );

  /// The pair itself, so two devices linking it write the same row.
  @override
  String get id => '$thingId:$businessId';

  @override
  HomeTable get table => HomeTable.thingBusinesses;

  @override
  Map<String, Object?> get columns => {
    'thing_id': thingId,
    'business_id': businessId,
  };
}

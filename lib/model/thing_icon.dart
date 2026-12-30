import 'package:material_ui/material_ui.dart';

/// The pictures a thing can have. The name is what is stored.
enum ThingIcon(final IconData glyph) {
  filter(Icons.filter_alt_outlined),
  car(Icons.directions_car_outlined),
  cooling(Icons.ac_unit),
  heating(Icons.local_fire_department_outlined),
  pool(Icons.pool),
  water(Icons.water_drop_outlined),
  power(Icons.bolt),
  appliance(Icons.kitchen_outlined),
  laundry(Icons.local_laundry_service_outlined),
  roof(Icons.roofing),
  door(Icons.door_front_door_outlined),
  garage(Icons.garage_outlined),
  yard(Icons.yard_outlined),
  paint(Icons.format_paint_outlined),
  safety(Icons.health_and_safety_outlined),
  other(Icons.home_repair_service_outlined);

  static ThingIcon named(String? name) => values.firstWhere(
    (icon) => icon.name == name,
    orElse: () => other,
  );
}

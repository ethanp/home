import 'package:ethan_ui/ethan_ui.dart';

import '../../model/thing.dart';

extension ThingConditionTone on ThingCondition {
  EStatusTone get tone => switch (this) {
    ThingCondition.good => EStatusTone.success,
    ThingCondition.aging => EStatusTone.warning,
    ThingCondition.broken => EStatusTone.danger,
  };
}

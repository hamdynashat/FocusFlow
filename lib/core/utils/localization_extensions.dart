import 'package:flutter/widgets.dart';
import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';

extension EnergyLevelLocalization on EnergyLevel {
  String localizedLabel(BuildContext context) {
    switch (this) {
      case EnergyLevel.low: return AppLocalizations.of(context).energyLow;
      case EnergyLevel.medium: return AppLocalizations.of(context).energyMedium;
      case EnergyLevel.high: return AppLocalizations.of(context).energyHigh;
    }
  }
}

extension TaskTypeLocalization on TaskType {
  String localizedLabel(BuildContext context) {
    switch (this) {
      case TaskType.deepWork: return AppLocalizations.of(context).taskDeep;
      case TaskType.lightWork: return AppLocalizations.of(context).taskLight;
    }
  }
}

extension DeadlineTypeLocalization on DeadlineType {
  String localizedLabel(BuildContext context) {
    switch (this) {
      case DeadlineType.none: return AppLocalizations.of(context).deadlineNone;
      case DeadlineType.flexible: return AppLocalizations.of(context).deadlineFlexible;
      case DeadlineType.soon: return AppLocalizations.of(context).deadlineSoon;
      case DeadlineType.urgent: return AppLocalizations.of(context).deadlineUrgent;
    }
  }
}

extension LifeAreaLocalization on LifeArea {
  String localizedLabel(BuildContext context) {
    switch (this) {
      case LifeArea.work: return AppLocalizations.of(context).areaWork;
      case LifeArea.health: return AppLocalizations.of(context).areaHealth;
      case LifeArea.learning: return AppLocalizations.of(context).areaLearning;
      case LifeArea.personal: return AppLocalizations.of(context).areaPersonal;
    }
  }
}

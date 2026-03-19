import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';

enum HiveStrengthBand {
  weak,
  medium,
  strong,
}

class ApiaryDashboardSummary {
  const ApiaryDashboardSummary({
    required this.apiary,
    required this.hiveCount,
    required this.alertCount,
    required this.weakCount,
    required this.mediumCount,
    required this.strongCount,
    required this.varroaAverage,
    required this.healthScore,
    required this.healthScore7dDelta,
    required this.healthScore30dDelta,
    required this.weakHives,
    required this.mediumHives,
    required this.strongHives,
  });

  final Apiary apiary;
  final int hiveCount;
  final int alertCount;
  final int weakCount;
  final int mediumCount;
  final int strongCount;
  final double varroaAverage;
  final int healthScore;
  final int healthScore7dDelta;
  final int healthScore30dDelta;
  final List<Hive> weakHives;
  final List<Hive> mediumHives;
  final List<Hive> strongHives;

  int get assessedHiveCount => weakCount + mediumCount + strongCount;

  double get weakShare => assessedHiveCount == 0 ? 0 : weakCount / assessedHiveCount;
  double get mediumShare => assessedHiveCount == 0 ? 0 : mediumCount / assessedHiveCount;
  double get strongShare => assessedHiveCount == 0 ? 0 : strongCount / assessedHiveCount;
}

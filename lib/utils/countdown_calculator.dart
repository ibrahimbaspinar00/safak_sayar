import '../models/countdown_stats.dart';

class CountdownCalculator {
  static CountdownStats calculate({
    required DateTime today,
    required DateTime deliveryDate,
    required DateTime dischargeDate,
  }) {
    final normalizedToday = _stripTime(today);
    final normalizedDelivery = _stripTime(deliveryDate);
    final normalizedDischarge = _stripTime(dischargeDate);

    var totalDays =
        normalizedDischarge.difference(normalizedDelivery).inDays + 1;
    if (totalDays < 1) {
      totalDays = 1;
    }

    if (normalizedToday.isBefore(normalizedDelivery)) {
      final daysUntilDelivery = normalizedDelivery
          .difference(normalizedToday)
          .inDays;
      return CountdownStats(
        remainingDays: totalDays,
        elapsedDays: 0,
        totalDays: totalDays,
        progress: 0,
        statusMessage: 'Birlige katilimina $daysUntilDelivery gun var.',
        isBeforeDelivery: true,
        isDischarged: false,
        daysUntilDelivery: daysUntilDelivery,
        daysSinceDischarge: 0,
      );
    }

    if (normalizedToday.isAfter(normalizedDischarge)) {
      final daysSinceDischarge = normalizedToday
          .difference(normalizedDischarge)
          .inDays;
      return CountdownStats(
        remainingDays: 0,
        elapsedDays: totalDays,
        totalDays: totalDays,
        progress: 1,
        statusMessage: 'Terhis oldunuz. Hayirli olsun.',
        isBeforeDelivery: false,
        isDischarged: true,
        daysUntilDelivery: 0,
        daysSinceDischarge: daysSinceDischarge,
      );
    }

    final elapsedDays =
        normalizedToday.difference(normalizedDelivery).inDays + 1;
    final remainingDays = normalizedDischarge
        .difference(normalizedToday)
        .inDays;
    final progress = (elapsedDays / totalDays).clamp(0, 1).toDouble();

    return CountdownStats(
      remainingDays: remainingDays,
      elapsedDays: elapsedDays,
      totalDays: totalDays,
      progress: progress,
      statusMessage: remainingDays == 0
          ? 'Son gun. Son duzluke girdin.'
          : 'Sabirla devam. Gunler hizla geciyor.',
      isBeforeDelivery: false,
      isDischarged: false,
      daysUntilDelivery: 0,
      daysSinceDischarge: 0,
    );
  }

  static DateTime _stripTime(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

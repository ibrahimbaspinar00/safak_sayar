class CountdownStats {
  const CountdownStats({
    required this.remainingDays,
    required this.elapsedDays,
    required this.totalDays,
    required this.progress,
    required this.statusMessage,
    required this.isBeforeDelivery,
    required this.isDischarged,
    required this.daysUntilDelivery,
    required this.daysSinceDischarge,
  });

  final int remainingDays;
  final int elapsedDays;
  final int totalDays;
  final double progress;
  final String statusMessage;
  final bool isBeforeDelivery;
  final bool isDischarged;
  final int daysUntilDelivery;
  final int daysSinceDischarge;
}

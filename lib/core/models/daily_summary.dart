import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_summary.freezed.dart';
part 'daily_summary.g.dart';

@freezed
class DailySummary with _$DailySummary {
  const factory DailySummary({
    required DateTime date,
    required double totalSales,
    required int totalOrders,
    required double averageOrderValue,
    required double cashSales,
    required double gcashSales,
    required int dineInCount,
    required int takeoutCount,
  }) = _DailySummary;

  factory DailySummary.fromJson(Map<String, dynamic> json) =>
      _$DailySummaryFromJson(json);
}

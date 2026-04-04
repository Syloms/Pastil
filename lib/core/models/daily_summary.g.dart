// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DailySummaryImpl _$$DailySummaryImplFromJson(Map<String, dynamic> json) =>
    _$DailySummaryImpl(
      date: DateTime.parse(json['date'] as String),
      totalSales: (json['totalSales'] as num).toDouble(),
      totalOrders: (json['totalOrders'] as num).toInt(),
      averageOrderValue: (json['averageOrderValue'] as num).toDouble(),
      cashSales: (json['cashSales'] as num).toDouble(),
      gcashSales: (json['gcashSales'] as num).toDouble(),
      dineInCount: (json['dineInCount'] as num).toInt(),
      takeoutCount: (json['takeoutCount'] as num).toInt(),
    );

Map<String, dynamic> _$$DailySummaryImplToJson(_$DailySummaryImpl instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'totalSales': instance.totalSales,
      'totalOrders': instance.totalOrders,
      'averageOrderValue': instance.averageOrderValue,
      'cashSales': instance.cashSales,
      'gcashSales': instance.gcashSales,
      'dineInCount': instance.dineInCount,
      'takeoutCount': instance.takeoutCount,
    };

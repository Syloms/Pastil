// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OrderImpl _$$OrderImplFromJson(Map<String, dynamic> json) => _$OrderImpl(
  id: json['id'] as String,
  orderNumber: (json['orderNumber'] as num).toInt(),
  orderType: $enumDecode(_$OrderTypeEnumMap, json['orderType']),
  status:
      $enumDecodeNullable(_$OrderStatusEnumMap, json['status']) ??
      OrderStatus.pending,
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
  subtotal: (json['subtotal'] as num).toDouble(),
  amountTendered: (json['amountTendered'] as num).toDouble(),
  changeAmount: (json['changeAmount'] as num).toDouble(),
  cashierId: json['cashierId'] as String,
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$OrderImplToJson(_$OrderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNumber': instance.orderNumber,
      'orderType': _$OrderTypeEnumMap[instance.orderType]!,
      'status': _$OrderStatusEnumMap[instance.status]!,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
      'subtotal': instance.subtotal,
      'amountTendered': instance.amountTendered,
      'changeAmount': instance.changeAmount,
      'cashierId': instance.cashierId,
      'completedAt': instance.completedAt?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$OrderTypeEnumMap = {
  OrderType.dineIn: 'dine_in',
  OrderType.takeout: 'takeout',
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.done: 'done',
  OrderStatus.cancelled: 'cancelled',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.gcash: 'gcash',
};

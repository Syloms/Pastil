import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

enum OrderType {
  @JsonValue('dine_in')
  dineIn,
  @JsonValue('takeout')
  takeout,
}

enum OrderStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('preparing')
  preparing,
  @JsonValue('done')
  done,
  @JsonValue('cancelled')
  cancelled,
}

enum PaymentMethod {
  @JsonValue('cash')
  cash,
  @JsonValue('gcash')
  gcash,
}

@freezed
class Order with _$Order {
  const factory Order({
    required String id,
    required int orderNumber,
    required OrderType orderType,
    @Default(OrderStatus.pending) OrderStatus status,
    required PaymentMethod paymentMethod,
    required double subtotal,
    required double amountTendered,
    required double changeAmount,
    required String cashierId,
    DateTime? completedAt,
    DateTime? createdAt,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

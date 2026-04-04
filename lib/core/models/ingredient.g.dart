// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IngredientImpl _$$IngredientImplFromJson(Map<String, dynamic> json) =>
    _$IngredientImpl(
      id: json['id'] as String,
      productId: json['productId'] as String,
      name: json['name'] as String,
      costPerUnit: (json['costPerUnit'] as num).toDouble(),
      unit: json['unit'] as String,
      qtyPerProduct: (json['qtyPerProduct'] as num).toDouble(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$IngredientImplToJson(_$IngredientImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'name': instance.name,
      'costPerUnit': instance.costPerUnit,
      'unit': instance.unit,
      'qtyPerProduct': instance.qtyPerProduct,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

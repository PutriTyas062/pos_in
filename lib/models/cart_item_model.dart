import 'item_model.dart';

class CartItemModel {
  final ItemModel item;
  int quantity;
  String? notes;

  CartItemModel({required this.item, this.quantity = 1, this.notes});

  double get subtotal => item.price * quantity;

  CartItemModel copyWith({ItemModel? item, int? quantity, String? notes}) {
    return CartItemModel(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }
}

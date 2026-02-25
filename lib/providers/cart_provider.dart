import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/item_model.dart';
import '../models/customer_model.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class CartProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  final List<CartItemModel> _items = [];
  CustomerModel? _selectedCustomer;
  double _discountPercent = 0;
  double _taxPercent = 0;
  String _paymentMethod = 'cash';
  String? _notes;

  List<CartItemModel> get items => _items;
  CustomerModel? get selectedCustomer => _selectedCustomer;
  double get discountPercent => _discountPercent;
  double get taxPercent => _taxPercent;
  String get paymentMethod => _paymentMethod;
  String? get notes => _notes;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);

  double get discountAmount => subtotal * (_discountPercent / 100);

  double get afterDiscount => subtotal - discountAmount;

  double get taxAmount => afterDiscount * (_taxPercent / 100);

  double get total => afterDiscount + taxAmount;

  bool get isEmpty => _items.isEmpty;

  void addItem(ItemModel item, {int quantity = 1, String? notes}) {
    final existingIndex = _items.indexWhere((e) => e.item.id == item.id);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
      if (notes != null) {
        _items[existingIndex].notes = notes;
      }
    } else {
      _items.add(CartItemModel(item: item, quantity: quantity, notes: notes));
    }

    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((e) => e.item.id == itemId);
    notifyListeners();
  }

  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((e) => e.item.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void incrementQuantity(String itemId) {
    final index = _items.indexWhere((e) => e.item.id == itemId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(String itemId) {
    final index = _items.indexWhere((e) => e.item.id == itemId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void updateItemNotes(String itemId, String? notes) {
    final index = _items.indexWhere((e) => e.item.id == itemId);
    if (index >= 0) {
      _items[index].notes = notes;
      notifyListeners();
    }
  }

  void setCustomer(CustomerModel? customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  void setDiscountPercent(double percent) {
    _discountPercent = percent.clamp(0, 100);
    notifyListeners();
  }

  void setTaxPercent(double percent) {
    _taxPercent = percent.clamp(0, 100);
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void setNotes(String? notes) {
    _notes = notes;
    notifyListeners();
  }

  Future<TransactionModel> checkout({
    required String storeId,
    String? employeeId,
    required double paymentAmount,
  }) async {
    if (_items.isEmpty) {
      throw Exception('Keranjang kosong');
    }

    if (paymentAmount < total) {
      throw Exception('Pembayaran kurang');
    }

    final transaction = await _transactionService.createTransaction(
      storeId: storeId,
      employeeId: employeeId,
      customerId: _selectedCustomer?.id,
      cartItems: _items,
      subtotal: subtotal,
      discountPercent: _discountPercent,
      discountAmount: discountAmount,
      taxPercent: _taxPercent,
      taxAmount: taxAmount,
      total: total,
      paymentMethod: _paymentMethod,
      paymentAmount: paymentAmount,
      changeAmount: paymentAmount - total,
      notes: _notes,
    );

    // Clear cart after successful transaction
    clear();

    return transaction;
  }

  void clear() {
    _items.clear();
    _selectedCustomer = null;
    _discountPercent = 0;
    _taxPercent = 0;
    _paymentMethod = 'cash';
    _notes = null;
    notifyListeners();
  }
}

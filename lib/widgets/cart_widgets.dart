import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../utils/helpers.dart';
import '../config/app_theme.dart';

class CartItemTile extends StatelessWidget {
  final CartItemModel cartItem;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const CartItemTile({
    super.key,
    required this.cartItem,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(cartItem.item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Item Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cartItem.item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyHelper.format(cartItem.item.price),
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    if (cartItem.notes != null && cartItem.notes!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          cartItem.notes!,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Quantity Controls
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: onDecrement,
                    iconSize: 24,
                    color: cartItem.quantity > 1
                        ? AppTheme.primaryColor
                        : Colors.grey,
                  ),
                  Text(
                    cartItem.quantity.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: onIncrement,
                    iconSize: 24,
                    color: AppTheme.primaryColor,
                  ),
                ],
              ),
              // Subtotal
              SizedBox(
                width: 90,
                child: Text(
                  CurrencyHelper.format(cartItem.subtotal),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartSummary extends StatelessWidget {
  final double subtotal;
  final double discountPercent;
  final double discountAmount;
  final double taxPercent;
  final double taxAmount;
  final double total;
  final VoidCallback? onDiscountTap;
  final VoidCallback? onTaxTap;

  const CartSummary({
    super.key,
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.taxPercent,
    required this.taxAmount,
    required this.total,
    this.onDiscountTap,
    this.onTaxTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          _buildRow('Subtotal', CurrencyHelper.format(subtotal)),
          if (discountAmount > 0) ...[
            const SizedBox(height: 8),
            _buildRow(
              'Diskon ${discountPercent > 0 ? '(${discountPercent.toStringAsFixed(0)}%)' : ''}',
              '-${CurrencyHelper.format(discountAmount)}',
              color: Colors.green,
              onTap: onDiscountTap,
            ),
          ],
          if (taxAmount > 0) ...[
            const SizedBox(height: 8),
            _buildRow(
              'Pajak ${taxPercent > 0 ? '(${taxPercent.toStringAsFixed(0)}%)' : ''}',
              CurrencyHelper.format(taxAmount),
              onTap: onTaxTap,
            ),
          ],
          const Divider(height: 24),
          _buildRow(
            'Total',
            CurrencyHelper.format(total),
            isBold: true,
            fontSize: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
    double fontSize = 14,
    VoidCallback? onTap,
  }) {
    final widget = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: fontSize,
            color: color,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: fontSize,
            color: color ?? (isBold ? AppTheme.primaryColor : null),
          ),
        ),
      ],
    );

    if (onTap != null) {
      return InkWell(onTap: onTap, child: widget);
    }
    return widget;
  }
}

class PaymentMethodSelector extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final methods = [
      {'id': 'cash', 'name': 'Tunai', 'icon': Icons.payments},
      {'id': 'qr', 'name': 'QRIS', 'icon': Icons.qr_code},
      {'id': 'transfer', 'name': 'Transfer', 'icon': Icons.account_balance},
      {'id': 'debit', 'name': 'Kartu Debit', 'icon': Icons.credit_card},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: methods.map((method) {
        final isSelected = selectedMethod == method['id'];
        return InkWell(
          onTap: () => onMethodSelected(method['id'] as String),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor : Colors.white,
              border: Border.all(
                color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  method['icon'] as IconData,
                  color: isSelected ? Colors.white : Colors.grey[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  method['name'] as String,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class QuickAmountButtons extends StatelessWidget {
  final double total;
  final Function(double) onAmountSelected;

  const QuickAmountButtons({
    super.key,
    required this.total,
    required this.onAmountSelected,
  });

  @override
  Widget build(BuildContext context) {
    final amounts = _generateQuickAmounts(total);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: amounts.map((amount) {
        return OutlinedButton(
          onPressed: () => onAmountSelected(amount),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: Text(CurrencyHelper.format(amount)),
        );
      }).toList(),
    );
  }

  List<double> _generateQuickAmounts(double total) {
    final List<double> amounts = [];

    // Exact amount
    amounts.add(total);

    // Round up to nearest 1000
    final roundedUp1000 = (total / 1000).ceil() * 1000.0;
    if (roundedUp1000 > total) amounts.add(roundedUp1000);

    // Round up to nearest 5000
    final roundedUp5000 = (total / 5000).ceil() * 5000.0;
    if (roundedUp5000 > total && !amounts.contains(roundedUp5000)) {
      amounts.add(roundedUp5000);
    }

    // Round up to nearest 10000
    final roundedUp10000 = (total / 10000).ceil() * 10000.0;
    if (roundedUp10000 > total && !amounts.contains(roundedUp10000)) {
      amounts.add(roundedUp10000);
    }

    // Round up to nearest 50000
    final roundedUp50000 = (total / 50000).ceil() * 50000.0;
    if (roundedUp50000 > total && !amounts.contains(roundedUp50000)) {
      amounts.add(roundedUp50000);
    }

    // Round up to nearest 100000
    final roundedUp100000 = (total / 100000).ceil() * 100000.0;
    if (roundedUp100000 > total && !amounts.contains(roundedUp100000)) {
      amounts.add(roundedUp100000);
    }

    amounts.sort();
    return amounts.take(6).toList();
  }
}

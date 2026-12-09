import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/error/failures.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/domain/entities/order_entity.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';

class OrderTicketController extends GetxController {
  final String symbol;
  final MarketController _marketController;
  final PortfolioController _portfolioController;

  OrderTicketController({
    required this.symbol,
    required MarketController marketController,
    required PortfolioController portfolioController,
    OrderSide initialSide = OrderSide.buy,
  }) : _marketController = marketController,
       _portfolioController = portfolioController {
    side.value = initialSide;
  }

  final Rx<OrderSide> side = OrderSide.buy.obs;
  final RxString rawQuantityInput = '1'.obs;
  final RxBool isSubmitting = false.obs;
  late final TextEditingController quantityTextController;

  @override
  void onInit() {
    super.onInit();
    quantityTextController = TextEditingController(text: '1');
  }

  void setSide(OrderSide newSide) {
    side.value = newSide;
  }

  void onQuantityChanged(String value) {
    rawQuantityInput.value = value;
  }

  void addQuickQuantity(int delta) {
    final current = parsedQuantity ?? 0;
    final next = (current + delta).clamp(1, 999999);
    quantityTextController.text = next.toString();
    quantityTextController.selection = TextSelection.fromPosition(
      TextPosition(offset: quantityTextController.text.length),
    );
    rawQuantityInput.value = next.toString();
  }

  void setMaxSellQuantity() {
    final held = _portfolioController.getHeldQuantity(symbol);
    if (held > 0) {
      quantityTextController.text = held.toString();
      quantityTextController.selection = TextSelection.fromPosition(
        TextPosition(offset: quantityTextController.text.length),
      );
      rawQuantityInput.value = held.toString();
    }
  }

  /// Parses strictly positive whole integers; returns null if empty, fractional, negative, or zero.
  int? get parsedQuantity {
    final trimmed = rawQuantityInput.value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.contains('.') || trimmed.contains(',')) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  Decimal get liveLtp => _marketController.observeTick(symbol).value.ltp;

  Decimal get projectedOrderValue {
    final qty = parsedQuantity;
    if (qty == null) return Decimal.zero;
    return (liveLtp * Decimal.fromInt(qty)).round(scale: 2);
  }

  Decimal get availableWalletBalance =>
      _portfolioController.walletBalance.value;

  int get availableHeldQuantity => _portfolioController.getHeldQuantity(symbol);

  /// Live inline validation error evaluated reactively on every tick and input change.
  String? get validationError {
    final trimmed = rawQuantityInput.value.trim();
    if (trimmed.isEmpty) {
      return 'Enter order quantity.';
    }
    if (trimmed.contains('.')) {
      return 'Fractional shares are not supported. Enter a whole number.';
    }
    final qty = int.tryParse(trimmed);
    if (qty == null || qty <= 0) {
      return 'Quantity must be a positive whole number (min 1).';
    }

    if (side.value == OrderSide.buy) {
      final requiredAmount = projectedOrderValue;
      if (requiredAmount > availableWalletBalance) {
        final shortfall = requiredAmount - availableWalletBalance;
        return 'Insufficient balance (Short by ${CurrencyFormatter.formatINR(shortfall)})';
      }
    } else {
      final held = availableHeldQuantity;
      if (held == 0) {
        return 'You do not hold any shares of $symbol to sell.';
      }
      if (qty > held) {
        return 'Exceeds held quantity (Available: $held share${held == 1 ? '' : 's'})';
      }
    }
    return null;
  }

  bool get canSubmit => !isSubmitting.value && validationError == null;

  Future<TradeOrderEntity?> submitOrder() async {
    if (!canSubmit) return null;
    final qty = parsedQuantity;
    if (qty == null) return null;

    isSubmitting.value = true;
    try {
      final order = await _portfolioController.executeMarketOrder(
        symbol: symbol,
        side: side.value,
        quantity: qty,
      );
      return order;
    } on Failure {
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    quantityTextController.dispose();
    super.onClose();
  }
}

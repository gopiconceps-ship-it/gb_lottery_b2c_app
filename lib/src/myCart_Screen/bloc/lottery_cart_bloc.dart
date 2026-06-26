import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/repos/preferences_repository.dart';
import 'package:gb_lottery/src/myCart_Screen/repo/lottery_cart_repository.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

part 'lottery_cart_event.dart';
part 'lottery_cart_state.dart';

class LotteryCartBloc extends Bloc<LotteryCartEvent, LotteryCartState> {
  final LotteryCartRepository _cartRepository;
  final PreferencesRepository _prefs;
  final _log = Logger();
  final String _blocId = const Uuid().v4();
  // Local cart key removed to ensure only API is used

  LotteryCartBloc({
    required LotteryCartRepository cartRepository,
    required PreferencesRepository preferences,
  }) : _cartRepository = cartRepository,
       _prefs = preferences,
       super(LotteryCartState.initial) {
    _log.i('LotteryCartBloc::Created (ID: $_blocId)');

    on<AddToCart>((event, emit) async {
      if (_isDrawPassed(event.item.drawDate, event.item.drawTime)) {
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () =>
                "Draw ${event.item.drawTime} on ${event.item.drawDate} has already passed.",
          ),
        );
        return;
      }

      final userId =
          _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";
      if (userId.isEmpty) {
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => "User session expired. Please login again.",
          ),
        );
        return;
      }

      emit(state.copyWith(status: () => LotteryCartStatus.loading));

      try {
        final currentItems = List<SelectedLotteryNumber>.from(state.items);

        // Check if item already exists (same number, same draw, same game)
        final existingIndex = currentItems.indexWhere(
          (i) =>
              i.label.trim() == event.item.label.trim() &&
              i.drawId == event.item.drawId &&
              i.gameId == event.item.gameId &&
              i.customerId == event.item.customerId,
        );

        if (existingIndex != -1) {
          final existingItem = currentItems[existingIndex];

          final updatedItem = SelectedLotteryNumber(
            label: existingItem.label,
            price:
                (existingItem.unitPrice *
                        (existingItem.quantity + event.item.quantity))
                    .toStringAsFixed(1),
            quantity: existingItem.quantity + event.item.quantity,
            lotteryId: existingItem.lotteryId,
            gameId: existingItem.gameId,
            drawTime: existingItem.drawTime,
            drawId: existingItem.drawId,
            unitPrice: existingItem.unitPrice,
            digits: existingItem.digits,
            drawDate: existingItem.drawDate,
            lotteryName: existingItem.lotteryName,
            stateName: existingItem.stateName,
            customerId: existingItem.customerId,
            customerName: existingItem.customerName,
            customerMobile: existingItem.customerMobile,
            userType: existingItem.userType,
          );

          currentItems[existingIndex] = updatedItem;
        } else {
          currentItems.add(event.item);
        }

        final sameDrawItems = currentItems
            .where((i) => i.drawId == event.item.drawId)
            .toList();

        await _cartRepository.addToCartServer(sameDrawItems, userId);

        // Local save removed

        final bool wasUpdate = existingIndex != -1;

        emit(
          state.copyWith(
            status: () => wasUpdate
                ? LotteryCartStatus.updateSuccess
                : LotteryCartStatus.addSuccess,
            message: () => wasUpdate
                ? "Cart updated successfully"
                : "Added to cart successfully",
            items: () => currentItems,
            totalPrice: () => _calculateTotalPrice(currentItems),
            totalCount: () => _calculateTotalCount(currentItems),
          ),
        );
      } catch (e) {
        _log.e("LotteryCartBloc::AddToCart::Error: $e");
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => e.toString(),
          ),
        );
      }
    });

    on<AddMultipleToCart>((event, emit) async {
      final userId =
          _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";
      if (userId.isEmpty) return;

      emit(state.copyWith(status: () => LotteryCartStatus.loading));

      try {
        final currentItems = List<SelectedLotteryNumber>.from(state.items);
        final validItems = <SelectedLotteryNumber>[];

        for (final item in event.items) {
          if (_isDrawPassed(item.drawDate, item.drawTime)) continue;

          validItems.add(item);

          final existingIndex = currentItems.indexWhere(
            (i) =>
                i.label.trim() == item.label.trim() &&
                i.drawId == item.drawId &&
                i.gameId == item.gameId &&
                i.customerId == item.customerId,
          );
          if (existingIndex != -1) {
            final existingItem = currentItems[existingIndex];

            currentItems[existingIndex] = SelectedLotteryNumber(
              label: existingItem.label,
              price:
                  (existingItem.unitPrice *
                          (existingItem.quantity + item.quantity))
                      .toStringAsFixed(1),
              quantity: existingItem.quantity + item.quantity,
              lotteryId: existingItem.lotteryId,
              gameId: existingItem.gameId,
              drawTime: existingItem.drawTime,
              drawId: existingItem.drawId,
              unitPrice: existingItem.unitPrice,
              digits: existingItem.digits,
              drawDate: existingItem.drawDate,
              lotteryName: existingItem.lotteryName,
              stateName: existingItem.stateName,
              customerId: existingItem.customerId,
              customerName: existingItem.customerName,
              customerMobile: existingItem.customerMobile,
              userType: existingItem.userType,
            );
          } else {
            currentItems.add(item);
          }
        }

        final Map<String, List<SelectedLotteryNumber>> drawWise = {};

        for (final item in currentItems) {
          final drawId = item.drawId ?? "";

          if (drawId.isEmpty) continue;

          drawWise.putIfAbsent(drawId, () => []);
          drawWise[drawId]!.add(item);
        }

        for (final entry in drawWise.entries) {
          await _cartRepository.addToCartServer(entry.value, userId);
        }
        _log.d("=========== FINAL STATE ITEMS ===========");
for (final item in currentItems) {
  _log.d(jsonEncode(item.toJson()));
}
_log.d("TOTAL ITEMS => ${currentItems.length}");
_log.d("TOTAL COUNT => ${_calculateTotalCount(currentItems)}");
_log.d("=========================================");
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.addSuccess,
            message: () => "Added ${event.items.length} items to cart",
            items: () => currentItems,
            totalPrice: () => _calculateTotalPrice(currentItems),
            totalCount: () => _calculateTotalCount(currentItems),
          ),
        );
      } catch (e) {
        _log.e("LotteryCartBloc::AddMultipleToCart::Error: $e");
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => e.toString(),
          ),
        );
      }
    });

    on<RemoveFromCart>((event, emit) async {
      if (event.index < 0 || event.index >= state.items.length) return;

      final userId =
          _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";

      emit(state.copyWith(status: () => LotteryCartStatus.loading));

      try {
        /// CURRENT ITEMS
        final currentItems = List<SelectedLotteryNumber>.from(state.items);

        /// REMOVE ITEM LOCALLY
        currentItems.removeAt(event.index);

        /// GROUP DRAW WISE
        final Map<String, List<SelectedLotteryNumber>> drawWise = {};

        for (final item in currentItems) {
          final drawId = item.drawId ?? "";

          if (drawId.isEmpty) continue;

          drawWise.putIfAbsent(drawId, () => []);
          drawWise[drawId]!.add(item);
        }

        /// CLEAR SERVER CART
        await _cartRepository.clearCartServer(userId);

        /// RE-ADD REMAINING ITEMS
        for (final entry in drawWise.entries) {
          await _cartRepository.addToCartServer(entry.value, userId);
        }

        /// REFRESH FROM SERVER
        final refreshedItems = await _cartRepository.getCartServer(userId);

        emit(
          state.copyWith(
            status: () => LotteryCartStatus.initial,
            items: () => refreshedItems,
            totalPrice: () => _calculateTotalPrice(refreshedItems),
            totalCount: () => _calculateTotalCount(refreshedItems),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => e.toString(),
          ),
        );
      }
    });
    on<ClearCart>((event, emit) async {
  final userId =
      _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";

  emit(state.copyWith(status: () => LotteryCartStatus.loading));

  try {
    if (userId.isNotEmpty) {
      await _cartRepository.clearCartServer(userId);
    }
    // ✅ Reset to zero immediately
    emit(LotteryCartState.initial);
  } catch (e) {
    _log.e('LotteryCartBloc::ClearCart::Error: $e');
    emit(
      state.copyWith(
        status: () => LotteryCartStatus.failure,
        message: () => "Failed to clear cart. Please try again.",
      ),
    );
  }
});
    on<ToggleCartVisibility>((event, emit) {
      emit(
        state.copyWith(
          status: () => LotteryCartStatus.initial,
          message: () => "",
          isCartVisible: () => event.visible ?? !state.isCartVisible,
        ),
      );
    });

    on<HideCart>((event, emit) {
      emit(state.copyWith(isCartVisible: () => false));
    });

    on<CheckoutCart>((event, emit) async {
      if (state.status == LotteryCartStatus.loading) return;

      _log.d('LotteryCartBloc::CheckoutCart -> Processing bulk checkout...');
      emit(state.copyWith(status: () => LotteryCartStatus.loading));

      try {
        final loginUserId =
            _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";
        // We use the modern bulk checkout approach
        final response = await _cartRepository.checkout(
          items: state.items,
          userType: event.userType,
          loginUserId: loginUserId,
        );

        _log.d(
          'LotteryCartBloc::CheckoutCart -> Success: ${response['message']}',
        );
        // Local clear removed
        emit(
          LotteryCartState.initial.copyWith(
            status: () => LotteryCartStatus.checkoutSuccess,
            message: () => response['message'] ?? "Order placed successfully!",
          ),
        );
      } catch (e) {
        _log.e("LotteryCartBloc::CheckoutCart::Error: $e");
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => e.toString(),
          ),
        );
      }
    });

    on<UpdateCartItem>((event, emit) async {
      _log.d("===== BLOC UPDATE =====");
      _log.d("Index : ${event.index}");
      _log.d("Label : ${event.item.label}");
      _log.d("Qty   : ${event.item.quantity}");
      _log.d("Price : ${event.item.price}");
      _log.d("DrawId: ${event.item.drawId}");
      _log.d("=======================");
      final userId =
          _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";

      if (userId.isEmpty) return;

      if (event.index < 0 || event.index >= state.items.length) {
        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => "Invalid item index",
          ),
        );
        return;
      }

      emit(state.copyWith(status: () => LotteryCartStatus.loading));

      try {
        /// COPY CURRENT ITEMS
        final updatedItems = List<SelectedLotteryNumber>.from(state.items);

        /// REPLACE EDITED ITEM
        updatedItems[event.index] = event.item;

        /// GROUP DRAW WISE
        final Map<String, List<SelectedLotteryNumber>> drawWise = {};

        for (final item in updatedItems) {
          final drawId = item.drawId ?? "";

          if (drawId.isEmpty) continue;

          drawWise.putIfAbsent(drawId, () => []);
          drawWise[drawId]!.add(item);
        }

        /// CLEAR SERVER CART
        await _cartRepository.clearCartServer(userId);

        /// RE-ADD FULL UPDATED CART
        for (final entry in drawWise.entries) {
          await _cartRepository.addToCartServer(entry.value, userId);
        }

        /// REFRESH FROM SERVER
        final refreshedItems = await _cartRepository.getCartServer(userId);

        emit(
          state.copyWith(
            status: () => LotteryCartStatus.updateSuccess,
            message: () => "Cart updated successfully",
            items: () => refreshedItems,
            totalPrice: () => _calculateTotalPrice(refreshedItems),
            totalCount: () => _calculateTotalCount(refreshedItems),
          ),
        );
      } catch (e) {
        _log.e("LotteryCartBloc::UpdateCartItem::Error: $e");

        emit(
          state.copyWith(
            status: () => LotteryCartStatus.failure,
            message: () => e.toString(),
          ),
        );
      }
    });

    on<LoadCart>((event, emit) async {
      await _performLoad(emit);
    });

    add(LoadCart());
  }

  Future<void> _performLoad(Emitter<LotteryCartState> emit) async {
    try {
      final userId =
          _prefs.getPreference(Constants.store.USER_ID)?.toString() ?? "";
      if (userId.isEmpty) {
        // If no user, cart should be empty
        emit(LotteryCartState.initial);
        return;
      }

      emit(state.copyWith(status: () => LotteryCartStatus.initial,items: () => [], totalPrice: () => 0.0, totalCount: () => 0));

      final items = await _cartRepository.getCartServer(userId);
      _log.i(
        "LotteryCartBloc::_performLoad -> Fetched ${items.length} items for userId: $userId",
      );

      emit(
        state.copyWith(
          status: () => LotteryCartStatus.initial,
          items: () => items,
          totalPrice: () => _calculateTotalPrice(items),
          totalCount: () => _calculateTotalCount(items),
        ),
      );

      // Local save removed
    } catch (e) {
      _log.e("LotteryCartBloc::_performLoad::Error: $e");
      // Fallback to empty list as requested - do not use local preferences
      emit(
        state.copyWith(
          status: () => LotteryCartStatus.initial,
          items: () => [],
          totalPrice: () => 0.0,
          totalCount: () => 0,
        ),
      );
    }
  }

  double _calculateTotalPrice(List<SelectedLotteryNumber> items) {
    return items.fold(0.0, (sum, item) {
      _log.d("UNIT PRICE => ${item.unitPrice}");
      _log.d("QUANTITY   => ${item.quantity}");
      _log.d("ITEM TOTAL => ${item.unitPrice * item.quantity}");

      return sum + (item.unitPrice * item.quantity);
    });
  }

  int _calculateTotalCount(List<SelectedLotteryNumber> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  bool _isDrawPassed(String drawDate, String drawTime) {
    try {
      final now = DateTime.now();
      final dateParts = drawDate.split('-');
      if (dateParts.length != 3) return false;
      final year = int.tryParse(dateParts[0]) ?? now.year;
      final month = int.tryParse(dateParts[1]) ?? now.month;
      final day = int.tryParse(dateParts[2]) ?? now.day;

      String timeString = drawTime.trim().toUpperCase();
      bool isPm = timeString.contains('PM');
      bool isAm = timeString.contains('AM');
      String cleanTime = timeString
          .replaceAll('AM', '')
          .replaceAll('PM', '')
          .trim();
      final timeParts = cleanTime.split(':');
      if (timeParts.length < 2) return false;

      int hour = int.tryParse(timeParts[0]) ?? 0;
      int minute = int.tryParse(timeParts[1]) ?? 0;

      if (isPm && hour < 12) hour += 12;
      if (isAm && hour == 12) hour = 0;

      final drawDateTime = DateTime(year, month, day, hour, minute);
      return drawDateTime.isBefore(now);
    } catch (e) {
      _log.e('LotteryCartBloc::_isDrawPassed::Error: $e');
      return false;
    }
  }
}

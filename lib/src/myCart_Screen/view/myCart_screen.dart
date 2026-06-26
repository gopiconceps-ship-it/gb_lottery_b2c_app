import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/view/transaction_status_page.dart';
import 'package:gb_lottery/src/wallet/bloc/wallet_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/view/widget/cart_item_card.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';

import 'package:gb_lottery/src/common/widgets/custom_success_snackbar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class MycartScreen extends StatefulWidget {
  const MycartScreen({super.key});

  @override
  State<MycartScreen> createState() => _MycartScreenState();
}

class _MycartScreenState extends State<MycartScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> showScrollButton = ValueNotifier(false);
  final ValueNotifier<bool> isAtBottom = ValueNotifier(false);
  bool _isReloadingAfterEdit = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final currentScroll = pos.pixels;
      final maxScroll = pos.maxScrollExtent;
      final showBtn = currentScroll > 120;
      final atBottom = currentScroll >= (maxScroll - 80);
      if (showScrollButton.value != showBtn) showScrollButton.value = showBtn;
      if (isAtBottom.value != atBottom) isAtBottom.value = atBottom;
    });
  }

  void _handleScrollAction() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final maxScroll = position.maxScrollExtent;
    final target = isAtBottom.value ? 0.0 : maxScroll;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 650),
      curve: Curves.fastOutSlowIn,
    );
  }

  // ✅ MOVED INSIDE CLASS
  void _onEditItem(
    SelectedLotteryNumber item,
    int index,
    LotteryModel lottery,
  ) {
    final cartBloc = context.read<LotteryCartBloc>();
    cartBloc.add(HideCart());

    context.push(
      '/lotterygame',
      extra: {
        'lottery': lottery,
        'game': item.gameId,
        'editingItem': item,
        'editingIndex': index,
      },
    ).then((_) {
      if (mounted) {
        setState(() => _isReloadingAfterEdit = true);
        cartBloc.add(LoadCart());
      }
    });
  }

  // ✅ MOVED INSIDE CLASS
  void _showClearConfirmation(LotteryCartBloc cartBloc) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF24232A),
        title: Text("Clear Cart", style: GoogleFonts.dmSans(color: Colors.white)),
        content: Text(
          "Are you sure you want to remove all items from your cart?",
          style: GoogleFonts.dmSans(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("Cancel", style: GoogleFonts.dmSans(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () {
              cartBloc.add(ClearCart());
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: Text("Clear All",
                style: GoogleFonts.dmSans(color: const Color(0xFFDFC45C))),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    showScrollButton.dispose();
    isAtBottom.dispose();
    super.dispose();
  }

@override
Widget build(BuildContext context) {
  final w = MediaQuery.of(context).size.width;
  final scale = w / 375;
  double s(double v) => v * scale;

  return BlocConsumer<LotteryCartBloc, LotteryCartState>(
    listener: (context, state) {
      if (_isReloadingAfterEdit &&
          (state.status == LotteryCartStatus.initial ||
              state.status == LotteryCartStatus.failure)) {
        setState(() => _isReloadingAfterEdit = false);
      }
      if (state.status == LotteryCartStatus.checkoutSuccess) {
        context.read<WalletBloc>().add(const FetchWallet());
        context.read<LotterySelectionBloc>().add(ResetSelection());
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const TransactionStatusPage(
              title: "Payment Successful",
              subtitle: "Your lottery purchase was completed successfully.",
              assetGif: "assets/gifs/success_check.gif",
              isPending: false,
            ),
          ),
        );
      } else if (state.status == LotteryCartStatus.failure) {
        setState(() => _isReloadingAfterEdit = false);
        CustomSuccessSnackbar.show(context, state.message, MessageType.error);
      }
    },
    builder: (context, state) {
      // ✅ Show spinner while reloading after edit (blocks old data flash)
      if (_isReloadingAfterEdit) {
        return Scaffold(
          appBar: DefaultTopNavigationBar(
            title: "My Cart",
            onBackTap: () {
              context.read<LotteryCartBloc>().add(HideCart());
              context.pop();
            },
          ),
          backgroundColor: const Color(0xFF0F1116),
          body: const Center(
            child: CircularProgressIndicator(color: Color(0xFFDFC45C)),
          ),
        );
      }

      // ✅ Normal initial loading
      if (state.status == LotteryCartStatus.loading && state.items.isEmpty) {
        return Scaffold(
          appBar: DefaultTopNavigationBar(
            title: "My Cart",
            onBackTap: () {
              context.read<LotteryCartBloc>().add(HideCart());
              context.pop();
            },
          ),
          backgroundColor: const Color(0xFF0F1116),
          body: const Center(
            child: CircularProgressIndicator(color: Color(0xFFDFC45C)),
          ),
        );
      }

      // ✅ Main Scaffold
      return Scaffold(
        appBar: DefaultTopNavigationBar(
          title: "My Cart ${state.items.isNotEmpty ? '(${state.totalCount})' : ''}",
          onBackTap: () {
            context.read<LotteryCartBloc>().add(HideCart());
            context.pop();
          },
          actions: [
            if (state.items.isNotEmpty)
              SizedBox(
                width: 36,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white),
                  onPressed: () => _showClearConfirmation(
                    context.read<LotteryCartBloc>(),
                  ),
                  tooltip: "Clear All",
                ),
              ),
          ],
        ),
        backgroundColor: const Color(0xFF0F1116),
        extendBody: true,
        bottomNavigationBar: state.items.isEmpty
            ? null
            : SafeArea(
                child: Container(
                  padding: EdgeInsets.fromLTRB(s(16), s(10), s(16), s(16)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        height: s(50),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24232A),
                          borderRadius: BorderRadius.circular(s(8)),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: s(15),
                          horizontal: s(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Amount',
                                style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: s(14),
                                    fontWeight: FontWeight.w600)),
                            Text('₹${state.totalPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: s(14),
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      SizedBox(height: s(10)),
                      GestureDetector(
                        onTap: () {
                          if (state.items.isEmpty ||
                              state.status == LotteryCartStatus.loading) return;
                          final walletState = context.read<WalletBloc>().state;
                          final double walletBalance =
                              walletState.wallet!.totalBalance!;
                          final double cartTotal = state.totalPrice;
                          if (walletBalance < cartTotal) {
                            CustomSuccessSnackbar.show(
                              context,
                              "Insufficient balance. Please check your wallet.",
                              MessageType.error,
                            );
                            return;
                          }
                          final selectionState =
                              context.read<LotterySelectionBloc>().state;
                          final firstItem = state.items.first;
                          final selectedLotteryId =
                              selectionState.selectedLottery?.id ??
                              firstItem.lotteryId;
                          final selectedTime =
                              selectionState.selectedTime ?? firstItem.drawTime;
                          final selectedDrawDate =
                              selectionState.selectedDate ?? firstItem.drawDate;
                          final selectedUserType =
                              firstItem.userType.toUpperCase();
                          final drawId =
                              selectionState.selectedRound?.drawId ??
                              firstItem.drawId ??
                              "";
                          context.read<LotteryCartBloc>().add(CheckoutCart(
                            lotteryId: selectedLotteryId,
                            drawId: drawId,
                            timeSlot: selectedTime,
                            drawDate: selectedDrawDate,
                            userType: selectedUserType,
                            customerId: firstItem.customerId,
                            customerName: firstItem.customerName,
                            customerMobile: firstItem.customerMobile,
                          ));
                        },
                        child: Container(
                          width: double.infinity,
                          height: s(50),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFFA89A5F), Color(0xFFDFC45C)],
                            ),
                            borderRadius: BorderRadius.circular(s(8)),
                          ),
                          child: state.status == LotteryCartStatus.loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text('Pay Now',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: s(16),
                                      fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        body: state.items.isEmpty
            ? SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: _buildEmptyState(context, s),
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.only(top: s(16), bottom: s(150)),
                cacheExtent: 1200,
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  final lottery = _createFallbackLottery(item);
                  return CartItemCard(
                    s: s,
                    item: item,
                    lottery: lottery,
                    onDelete: () {
                      final selectionBloc = context.read<LotterySelectionBloc>();
                      if (selectionBloc.state.editingIndex == index) {
                        selectionBloc.add(ResetSelection());
                      }
                      context.read<LotteryCartBloc>().add(RemoveFromCart(index));
                    },
                    onEdit: () => _onEditItem(item, index, lottery),
                  );
                },
              ),
        floatingActionButton: ValueListenableBuilder<bool>(
          valueListenable: showScrollButton,
          builder: (context, visible, child) {
            if (!visible) return const SizedBox.shrink();
            return ValueListenableBuilder<bool>(
              valueListenable: isAtBottom,
              builder: (context, atBottom, child) {
                return FloatingActionButton(
                  elevation: 4,
                  backgroundColor: const Color(0xFF24232A),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: const Color(0xFFDFC45C).withOpacity(0.8),
                      width: 1,
                    ),
                  ),
                  onPressed: _handleScrollAction,
                  child: Icon(
                    atBottom
                        ? Icons.keyboard_double_arrow_up
                        : Icons.keyboard_double_arrow_down,
                    color: const Color(0xFFFFFFFF),
                  ),
                );
              },
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      );
    },
  );
}

  LotteryModel _createFallbackLottery(SelectedLotteryNumber item) {
    return LotteryModel(
      id: item.lotteryId,
      drawName: item.lotteryName,
      cutoffTime: 0,
      type: "lottery",
      stateName: item.stateName,
      days: const [],
      drawTimes: [item.drawTime],
      games: const [],
    );
  }
}


Widget _buildEmptyState(BuildContext context, double Function(double) s) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: s(120),
          height: s(120),
          decoration: BoxDecoration(
            color: const Color(0xFF24232A),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDFC45C).withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            size: s(60),
            color: const Color(0xFFDFC45C),
          ),
        ),
        SizedBox(height: s(32)),
        Text(
          "Your Cart is Empty",
          style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: s(22),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: s(12)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s(40)),
          child: Text(
            "Looks like you haven't added any tickets yet. Explore lotteries and start playing!",
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: Colors.white60,
              fontSize: s(14),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        SizedBox(height: s(40)),
        GestureDetector(
          onTap: () => context.go('/lotteryhome'),
          child: Container(
            width: s(200),
            height: s(50),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFA89A5F), Color(0xFFDFC45C)],
              ),
              borderRadius: BorderRadius.circular(s(25)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDFC45C).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              "Explore Lotteries",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: s(16),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// Update the function signature:
void _showClearConfirmation(BuildContext context, LotteryCartBloc cartBloc) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF24232A),
      title: Text("Clear Cart", style: GoogleFonts.dmSans(color: Colors.white)),
      content: Text(
        "Are you sure you want to remove all items from your cart?",
        style: GoogleFonts.dmSans(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text("Cancel", style: GoogleFonts.dmSans(color: Colors.white60)),
        ),
        TextButton(
          onPressed: () {
            cartBloc.add(ClearCart()); // ← use passed bloc
            Navigator.pop(dialogContext);
            Navigator.pop(context); 
          },
          child: Text("Clear All",
              style: GoogleFonts.dmSans(color: const Color(0xFFDFC45C))),
        ),
      ],
    ),
  );
}

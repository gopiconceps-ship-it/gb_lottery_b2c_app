import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';

import 'package:gb_lottery/src/lottery_games/view/widget/lottery_dropdown_widget.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_footer_bar.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_info_card.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card_double.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card_triple.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card_four.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card_five.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/search_field_widget.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/selected_lottery_number.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/time_slot_picker.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/lottery_number_card_special.dart';
import 'package:gb_lottery/src/lottery_games/view/widget/special_series_card.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';

import 'package:gb_lottery/src/common/models/lottery_model.dart';

import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/games/lottery_games_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';

import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';

import 'package:gb_lottery/src/common/widgets/custom_success_snackbar.dart';
import 'package:go_router/go_router.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';

class LotteryGamesPage extends StatefulWidget {
  final LotteryModel? initialLottery;
  final String? categoryFilter;
  final String? initialGameId;
  final SelectedLotteryNumber? editingItem;
  final int? editingIndex;

  const LotteryGamesPage({
    super.key,
    this.initialLottery,
    this.categoryFilter,
    this.initialGameId,
    this.editingItem,
    this.editingIndex,
  });

  @override
  State<LotteryGamesPage> createState() => _LotteryGamesPageState();
}

class _LotteryGamesPageState extends State<LotteryGamesPage> {
  bool _cartEditPending = false;
  bool _isPageReady = false; // ← CHANGE 1: added flag
  final _log = Logger();

  bool _isDrawTimeValid(String drawDate, String timeSlot) {
    try {
      final dateTimeString = '$drawDate $timeSlot';
      final drawDateTime = DateTime.parse(dateTimeString);
      return drawDateTime.isAfter(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  List<String> _getFilteredDrawTimes(LotteryModel? lottery) {
    if (lottery == null || lottery.drawTimes.isEmpty) return ["--:--"];

    final now = DateTime.now();
    final cutoffMinutes = lottery.cutoffTime;

    final filtered = lottery.drawTimes.where((timeStr) {
      final parts = timeStr.split(':');
      if (parts.length != 2) return true;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;

      final drawTime = DateTime(now.year, now.month, now.day, hour, minute);
      final cutoffTime = drawTime.subtract(Duration(minutes: cutoffMinutes));

      return cutoffTime.isAfter(now);
    }).toList();

    if (filtered.isEmpty) {
      return lottery.drawTimes;
    }
    return filtered;
  }

  String _getDrawCategory(LotteryModel? lottery) {
    if (lottery == null || lottery.drawTimes.isEmpty) return "Select Draw Time";

    final validToday = lottery.drawTimes.any((timeStr) {
      final parts = timeStr.split(':');
      if (parts.length != 2) return false;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      final drawTime = DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        hour,
        minute,
      );
      return drawTime
          .subtract(Duration(minutes: lottery.cutoffTime))
          .isAfter(DateTime.now());
    });

    return validToday ? "Select Draw Time" : "Next Day Draws";
  }

  @override
  void initState() {
    super.initState();
    final selBloc = context.read<LotterySelectionBloc>();
    final isEditing = widget.editingItem != null;

    if (isEditing) {
      context.read<LotteryGamesBloc>().add(
        FetchLotteryGames(lotteryId: widget.initialLottery!.id),
      );
    } else {
      selBloc.add(InitializeSelection());

      if (widget.initialLottery != null) {
        selBloc.add(SelectLottery(widget.initialLottery!));
        context.read<LotteryGamesBloc>().add(
          FetchLotteryGames(lotteryId: widget.initialLottery!.id),
        );
      } else {
        final currentState = selBloc.state;
        if (currentState.selectedLottery != null) {
          selBloc.add(SelectLottery(currentState.selectedLottery!));
        }
      }
    }
  }

  void _onAddMultipleToCart({required List<SelectedLotteryNumber> items}) {
    final selState = context.read<LotterySelectionBloc>().state;

    if (items.isEmpty) return;

    List<SelectedLotteryNumber> processedItems = items;

    if (selState.editingIndex != null && selState.editingItem != null) {
      final original = selState.editingItem!;

      processedItems = items.map((item) {
        return SelectedLotteryNumber(
          label: item.label,
          price: item.price,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          digits: item.digits,
          drawTime: item.drawTime.isNotEmpty ? item.drawTime : original.drawTime,
          drawDate: item.drawDate.isNotEmpty ? item.drawDate : original.drawDate,
          drawId: (item.drawId != null && item.drawId!.isNotEmpty)
              ? item.drawId
              : original.drawId,
          lotteryId: original.lotteryId,
          lotteryName: original.lotteryName,
          stateName: original.stateName,
          gameId: original.gameId,
          customerId: original.customerId,
          customerName: original.customerName,
          customerMobile: original.customerMobile,
          userType: original.userType,
        );
      }).toList();
    }

    final hasEmptyDrawId = processedItems.any(
      (item) => item.drawId == null || item.drawId!.isEmpty,
    );
    if (hasEmptyDrawId) {
      CustomSuccessSnackbar.show(
        context,
        "Lottery rounds are still loading. Please wait a moment.",
        MessageType.error,
      );
      return;
    }

    if (selState.editingIndex != null) {
      _cartEditPending = true;
      context.read<LotteryCartBloc>().add(
        UpdateCartItem(selState.editingIndex!, processedItems.first),
      );
    } else {
      context.read<LotteryCartBloc>().add(AddMultipleToCart(processedItems));
    }
  }

  @override
  Widget build(BuildContext context) {
    final themedata = theme.context.of(context);
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    return BlocBuilder<LotteryCartBloc, LotteryCartState>(
      builder: (context, cartState) {
        return Scaffold(
          appBar: DefaultTopNavigationBar(title: "Buy Tickets"),
          bottomNavigationBar: LotteryFooterBar(
            totalAmount: cartState.totalPrice,
            totalNumbers: cartState.totalCount,
            onToggle: () {
              if (cartState.items.isNotEmpty) {
                context.read<LotteryCartBloc>().add(ToggleCartVisibility());
              }
            },
          ),
          bottomSheet: cartState.isCartVisible
              ? MyNumberSummaryView(
                  selectedNumbers: cartState.items,
                  onClearAll: () {
                    context.read<LotteryCartBloc>().add(ClearCart());
                  },
                  onDeleteItem: (index) {
                    context.read<LotteryCartBloc>().add(RemoveFromCart(index));
                  },
                )
              : null,
          backgroundColor: themedata.scaffoldBackgroundColor,
          body: MultiBlocListener(
            listeners: [
              BlocListener<LotteryCartBloc, LotteryCartState>(
                listener: (context, state) {
                  if (state.status == LotteryCartStatus.addSuccess ||
                      state.status == LotteryCartStatus.updateSuccess) {
                    CustomSuccessSnackbar.show(
                      context,
                      state.message,
                      MessageType.success,
                    );
                    if (state.status == LotteryCartStatus.updateSuccess &&
                        _cartEditPending) {
                      _cartEditPending = false;
                      context.pop();
                    }
                  } else if (state.status == LotteryCartStatus.failure) {
                    _cartEditPending = false;
                    CustomSuccessSnackbar.show(
                      context,
                      state.message,
                      MessageType.error,
                    );
                  }
                },
              ),
              BlocListener<LotteryBloc, LotteryState>(
                listener: (context, state) {
                  if (state.status == LotteryStatus.success &&
                      state.lotteries.isNotEmpty) {
                    final selState =
                        context.read<LotterySelectionBloc>().state;
                    if (selState.selectedLottery == null) {
                      final first = state.lotteries.first;
                      context
                          .read<LotterySelectionBloc>()
                          .add(SelectLottery(first));
                      context.read<LotteryGamesBloc>().add(
                        FetchLotteryGames(lotteryId: first.id),
                      );
                      final validTimes = _getFilteredDrawTimes(first);
                      if (validTimes.isNotEmpty) {
                        context.read<LotterySelectionBloc>().add(
                          SelectTimeSlot(validTimes.first),
                        );
                      }
                    }
                  }
                },
              ),
              BlocListener<LotterySelectionBloc, LotterySelectionState>(
                listenWhen: (prev, curr) =>
                    prev.selectedLottery != curr.selectedLottery &&
                    curr.editingItem == null,
                listener: (context, state) {
                  if (state.selectedLottery != null) {
                    final validTimes =
                        _getFilteredDrawTimes(state.selectedLottery);
                    if (validTimes.isNotEmpty) {
                      context.read<LotterySelectionBloc>().add(
                        SelectTimeSlot(validTimes.first),
                      );
                    }
                  }
                },
              ),
              // ← CHANGE 2: added LotteryGamesBloc listener
              BlocListener<LotteryGamesBloc, LotteryGamesState>(
                listener: (context, state) {
                  if (!_isPageReady &&
                      (state.status == LotteryGamesStatus.success ||
                          state.status == LotteryGamesStatus.failure)) {
                    final selState =
                        context.read<LotterySelectionBloc>().state;
                    final roundReady = selState.editingItem != null ||
                        selState.selectedRound != null;
                    if (roundReady) {
                      setState(() => _isPageReady = true);
                    }
                  }
                },
              ),
              // ← CHANGE 2: added selectedRound listener
              BlocListener<LotterySelectionBloc, LotterySelectionState>(
                listenWhen: (prev, curr) =>
                    prev.selectedRound != curr.selectedRound,
                listener: (context, state) {
                  if (!_isPageReady && state.selectedRound != null) {
                    final gamesState =
                        context.read<LotteryGamesBloc>().state;
                    if (gamesState.status == LotteryGamesStatus.success) {
                      setState(() => _isPageReady = true);
                    }
                  }
                },
              ),
            ],
            child: BlocBuilder<LotteryBloc, LotteryState>(
              builder: (context, lotteryState) {
                return BlocBuilder<LotterySelectionBloc, LotterySelectionState>(
                  builder: (context, selState) {
                    return BlocBuilder<LotteryGamesBloc, LotteryGamesState>(
                      builder: (context, gamesState) {
                        // ← CHANGE 3: replaced isLoading with _isPageReady flag
                        // final isLoading = !_isPageReady;

                        // if (isLoading) {
                        //   return const Center(
                        //     child: CircularProgressIndicator(
                        //       color: Color(0xFFDFC45C),
                        //     ),
                        //   );
                        // }

                        return RefreshIndicator(
                          onRefresh: () async {
                            context.read<LotteryBloc>().add(FetchLotteries());
                            if (selState.selectedLottery != null) {
                              context.read<LotteryGamesBloc>().add(
                                FetchLotteryGames(
                                  lotteryId: selState.selectedLottery!.id,
                                ),
                              );
                            }
                          },
                          color: const Color(0xFFDFC45C),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: s(16),
                                top: s(30),
                                right: s(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BlocBuilder<LotteryBloc, LotteryState>(
                                    builder: (context, state) {
                                      final lotteries =
                                          state.lotteries.where((l) {
                                        if (widget.initialLottery != null) {
                                          return l.id ==
                                              widget.initialLottery!.id;
                                        }
                                        if (widget.categoryFilter == "ABC") {
                                          return l.hasABC;
                                        }
                                        if (widget.categoryFilter == "YZABC") {
                                          return l.hasYZABC;
                                        }
                                        if (widget.categoryFilter ==
                                            "SPECIAL_SERIES") {
                                          return l.hasSpecialSeries;
                                        }
                                        return true;
                                      }).toList();

                                      final lotteryNames =
                                          lotteries.map((l) => l.drawName).toList();

                                      return LotteryDropdownWidget(
                                        s: s,
                                        text: selState.selectedLottery
                                                ?.drawName ??
                                            "Select a Lottery",
                                        items: lotteryNames,
                                        isEnabled: widget.initialLottery == null,
                                        onSelected: (value) {
                                          final picked = lotteries.firstWhere(
                                            (l) => l.drawName == value,
                                          );
                                          context
                                              .read<LotterySelectionBloc>()
                                              .add(SelectLottery(picked));
                                          context
                                              .read<LotteryGamesBloc>()
                                              .add(FetchLotteryGames(
                                                  lotteryId: picked.id));
                                        },
                                      );
                                    },
                                  ),
                                  SizedBox(height: s(30)),
                                  if (widget.categoryFilter !=
                                      "SPECIAL_SERIES") ...[
                                    Text(
                                      _getDrawCategory(
                                          selState.selectedLottery),
                                      style: TextStyles.dmSans16SemiBold
                                          .copyWith(
                                        color: themedata
                                            .textTheme.bodyLarge?.color,
                                        fontSize: s(16),
                                      ),
                                    ),
                                    SizedBox(height: s(10)),
                                    TimeSlotPicker(
                                      s: s,
                                      slots: _getFilteredDrawTimes(
                                        selState.selectedLottery,
                                      ),
                                      selectedTime: selState.selectedTime,
                                      onSelectionChanged: (time) => context
                                          .read<LotterySelectionBloc>()
                                          .add(SelectTimeSlot(time)),
                                    ),
                                  ],
                                  if (widget.categoryFilter !=
                                      "SPECIAL_SERIES") ...[
                                    SizedBox(height: s(13)),
                                    LotteryInfoCard(
                                      s: s,
                                      lottery: selState.selectedLottery,
                                      drawTime: selState.selectedTime,
                                      drawDate: selState.selectedDate,
                                      drawId: selState.selectedRound?.drawId,
                                    ),
                                  ],
                                  SizedBox(height: s(14)),
                                  _buildGamesList(s, selState, true),
                                  const SizedBox(height: 76),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildGamesList(
    double Function(double) s,
    LotterySelectionState selState,
    bool isLotteryAllowed,
  ) {
    if (selState.selectedLottery == null || selState.selectedTime == null) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<LotteryGamesBloc, LotteryGamesState>(
      builder: (context, state) {
        // if (state.status == LotteryGamesStatus.loading) {
        //   return const Center(
        //     child: Padding(
        //       padding: EdgeInsets.all(20.0),
        //       child: CircularProgressIndicator(),
        //     ),
        //   );
        // }
        if (state.status == LotteryGamesStatus.failure) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        List<dynamic> games =
            (selState.selectedLottery?.games.isNotEmpty == true)
                ? selState.selectedLottery!.games
                : state.lotteries.expand((l) => l.games).toList();

        if (widget.categoryFilter == "ABC") {
          games = games
              .where((g) => g.isABC && g.series != "SPECIAL_SERIES")
              .toList();
        } else if (widget.categoryFilter == "YZABC") {
          games = games
              .where((g) => g.isYZABC && g.series != "SPECIAL_SERIES")
              .toList();
        } else if (widget.categoryFilter == "SPECIAL_SERIES") {
          games = games.where((g) => g.series == "SPECIAL_SERIES").toList();
        } else if (widget.initialGameId == null) {
          games = games.where((g) => g.series != "SPECIAL_SERIES").toList();
        }

        if (widget.initialGameId != null) {
          games = games.where((g) => g.id == widget.initialGameId).toList();
        }

        if (games.isEmpty) {
          return _buildEmptyGames(s);
        }

        final abcGames = games.where((g) => g.series == "ABC").toList();
        final yzabcGames = games.where((g) => g.series == "YZABC").toList();
        final specialGames =
            games.where((g) => g.series == "SPECIAL_SERIES").toList();

        Widget gamesContent = ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            if (specialGames.isNotEmpty) ...[
              _buildSectionHeader("Special Series", s),
              ...specialGames.map(
                (game) => Padding(
                  padding: EdgeInsets.only(bottom: s(10)),
                  child: _buildGameCard(game, s, selState),
                ),
              ),
            ],
            if (abcGames.isNotEmpty) ...[
              _buildSectionHeader("ABC Games", s),
              ...abcGames.map(
                (game) => Padding(
                  padding: EdgeInsets.only(bottom: s(10)),
                  child: _buildGameCard(game, s, selState),
                ),
              ),
            ],
            if (yzabcGames.isNotEmpty) ...[
              _buildSectionHeader("YZABC Games", s),
              ...yzabcGames.map(
                (game) => Padding(
                  padding: EdgeInsets.only(bottom: s(10)),
                  child: _buildGameCard(game, s, selState),
                ),
              ),
            ],
            ...games
                .where(
                  (g) =>
                      g.series != "ABC" &&
                      g.series != "YZABC" &&
                      g.series != "SPECIAL_SERIES",
                )
                .map(
                  (game) => Padding(
                    padding: EdgeInsets.only(bottom: s(10)),
                    child: _buildGameCard(game, s, selState),
                  ),
                ),
          ],
        );

        if (!isLotteryAllowed) {
          gamesContent = Opacity(
            opacity: 0.5,
            child: IgnorePointer(ignoring: true, child: gamesContent),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isLotteryAllowed)
              Padding(
                padding: EdgeInsets.only(bottom: s(16)),
                child: Container(
                  padding: EdgeInsets.all(s(12)),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(s(8)),
                    border: Border.all(
                      color: Colors.redAccent.withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: Colors.redAccent,
                        size: s(20),
                      ),
                      SizedBox(width: s(10)),
                      Expanded(
                        child: Text(
                          "This lottery is not assigned to you. You can only view it but cannot play or add games.",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: s(13),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            gamesContent,
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, double Function(double) s) {
    return Padding(
      padding: EdgeInsets.fromLTRB(s(16), s(8), s(16), s(6)),
      child: Text(
        title,
        style: GoogleFonts.dmSans(
          color: const Color(0xFFDFC45C),
          fontSize: s(15),
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildGameCard(
    dynamic game,
    double Function(double) s,
    LotterySelectionState selState,
  ) {
    String seriesStr = game.series;
    final int digits = game.digits is int
        ? game.digits
        : (game.digits as num).toInt();

    final String currentUserType = selState.selectedType.toLowerCase();
    final String currentDrawId = selState.selectedRound?.drawId ?? "";

    if (digits >= 3) {
      if (seriesStr.length > digits) {
        seriesStr = seriesStr.substring(seriesStr.length - digits);
      }
    } else {
      if (seriesStr.length > 3) {
        seriesStr = seriesStr.substring(seriesStr.length - 3);
      }
    }
    final seriesLetters = seriesStr.split('');

    final bool isEditingCurrentGame =
        selState.editingItem != null &&
        selState.editingItem!.gameId == game.id;

    _log.d("================================");
    _log.d("GAME ID      : ${game.id}");
    _log.d("EDIT ITEM ID : ${selState.editingItem?.gameId}");
    _log.d("IS EDITING   : $isEditingCurrentGame");
    if (selState.editingItem != null) {
      _log.d("LABEL        : ${selState.editingItem!.label}");
      _log.d("QUANTITY     : ${selState.editingItem!.quantity}");
      _log.d("DRAW ID      : ${selState.editingItem!.drawId}");
    }
    _log.d("================================");

    final Map<String, String>? initialValues = isEditingCurrentGame
        ? {
            selState.editingItem!.label.split('=')[0]:
                selState.editingItem!.label.split('=')[1],
          }
        : null;
    _log.d("INITIAL VALUES => $initialValues");

    final int? initialQuantity =
        isEditingCurrentGame ? selState.editingItem!.quantity : null;

    if (game.series == "SPECIAL_SERIES" && game.serialPrefix != null) {
      return SpecialSeriesCard(
        s: s,
        game: game,
        lottery: selState.selectedLottery,
        onAdd: (items) => _onAddMultipleToCart(items: items),
        onRemove: (item) {},
      );
    }

    if (game.digits == 1) {
      return LotteryNumberCard(
        s: s,
        gameType: game.name,
        prize: "Win ₹${game.priceAmount}",
        ticketPrice: "₹${game.price}",
        letters: seriesLetters.isNotEmpty ? seriesLetters : const ["A", "B", "C"],
        initialValues: initialValues,
        initialQuantity: initialQuantity,
        onAdd: (letter, values, qty, price) => _onAddMultipleToCart(
          items: values
              .map<SelectedLotteryNumber>(
                (val) => SelectedLotteryNumber(
                  label: "$letter=$val",
                  price: "$price",
                  quantity: qty,
                  lotteryId: selState.selectedLottery?.id ?? "",
                  gameId: game.id,
                  drawTime: selState.selectedTime ?? "",
                  drawId: currentDrawId,
                  unitPrice: game.price.toDouble(),
                  digits: game.digits,
                  drawDate: selState.selectedDate ?? "",
                  lotteryName: selState.selectedLottery?.drawName ?? "Lottery",
                  stateName: selState.selectedLottery?.stateName ?? "",
                  userType: currentUserType,
                ),
              )
              .toList(),
        ),
      );
    } else if (game.digits == 2) {
      List<List<String>> rows = [];
      if (seriesLetters.length >= 2) {
        for (int i = 0; i < seriesLetters.length; i++) {
          for (int j = i + 1; j < seriesLetters.length; j++) {
            rows.add([seriesLetters[i], seriesLetters[j]]);
          }
        }
      } else {
        rows = const [
          ["A", "B"],
          ["A", "C"],
          ["B", "C"],
        ];
      }
      return LotteryNumberCardDouble(
        s: s,
        lotteryType: game.name,
        prize: "Win ₹${game.priceAmount}",
        ticketPrice: "₹${game.price}",
        initialValues: initialValues,
        initialQuantity: initialQuantity,
        onAdd: (letter, values, qty, price) => _onAddMultipleToCart(
          items: values
              .map<SelectedLotteryNumber>(
                (val) => SelectedLotteryNumber(
                  label: "$letter=$val",
                  price: "$price",
                  quantity: qty,
                  lotteryId: selState.selectedLottery?.id ?? "",
                  gameId: game.id,
                  drawTime: selState.selectedTime ?? "",
                  drawId: currentDrawId,
                  unitPrice: game.price.toDouble(),
                  digits: game.digits,
                  drawDate: selState.selectedDate ?? "",
                  lotteryName: selState.selectedLottery?.drawName ?? "Lottery",
                  stateName: selState.selectedLottery?.stateName ?? "",
                  userType: currentUserType,
                ),
              )
              .toList(),
        ),
        rows: rows,
      );
    } else if (game.digits == 3) {
      return LotteryNumberCardTriple(
        s: s,
        lotteryType: game.name,
        prize: "Win ₹${game.priceAmount}",
        ticketPrice: "₹${game.price}",
        letters: seriesLetters.isNotEmpty ? seriesLetters : const ["A", "B", "C"],
        initialValues: initialValues,
        initialQuantity: initialQuantity,
        onAdd: (label, values, isBox, qty, price) => _onAddMultipleToCart(
          items: values
              .map<SelectedLotteryNumber>(
                (val) => SelectedLotteryNumber(
                  label: "$label=$val",
                  price: "$price",
                  quantity: qty,
                  lotteryId: selState.selectedLottery?.id ?? "",
                  gameId: game.id,
                  drawTime: selState.selectedTime ?? "",
                  drawId: currentDrawId,
                  unitPrice: game.price.toDouble(),
                  digits: game.digits,
                  drawDate: selState.selectedDate ?? "",
                  lotteryName: selState.selectedLottery?.drawName ?? "Lottery",
                  stateName: selState.selectedLottery?.stateName ?? "",
                  userType: currentUserType,
                ),
              )
              .toList(),
        ),
      );
    } else if (game.digits == 4) {
      return LotteryNumberCardFour(
        s: s,
        lotteryType: game.name,
        prize: "Win ₹${game.priceAmount}",
        ticketPrice: "₹${game.price}",
        letters: seriesLetters.isNotEmpty
            ? seriesLetters
            : const ["Z", "A", "B", "C"],
        initialValues: initialValues,
        initialQuantity: initialQuantity,
        onAdd: (label, values, isBox, qty, price) => _onAddMultipleToCart(
          items: values
              .map<SelectedLotteryNumber>(
                (val) => SelectedLotteryNumber(
                  label: "$label=$val",
                  price: "$price",
                  quantity: qty,
                  lotteryId: selState.selectedLottery?.id ?? "",
                  gameId: game.id,
                  drawTime: selState.selectedTime ?? "",
                  drawId: currentDrawId,
                  unitPrice: game.price.toDouble(),
                  digits: game.digits,
                  drawDate: selState.selectedDate ?? "",
                  lotteryName: selState.selectedLottery?.drawName ?? "Lottery",
                  stateName: selState.selectedLottery?.stateName ?? "",
                  userType: currentUserType,
                ),
              )
              .toList(),
        ),
      );
    } else if (game.digits == 5) {
      return LotteryNumberCardFive(
        s: s,
        lotteryType: game.name,
        prize: "Win ₹${game.priceAmount}",
        ticketPrice: "₹${game.price}",
        letters: seriesLetters.isNotEmpty
            ? seriesLetters
            : const ["Y", "Z", "A", "B", "C"],
        initialValues: initialValues,
        initialQuantity: initialQuantity,
        onAdd: (label, values, isBox, qty, price) => _onAddMultipleToCart(
          items: values
              .map<SelectedLotteryNumber>(
                (val) => SelectedLotteryNumber(
                  label: "$label=$val",
                  price: "$price",
                  quantity: qty,
                  lotteryId: selState.selectedLottery?.id ?? "",
                  gameId: game.id,
                  drawTime: selState.selectedTime ?? "",
                  drawId: currentDrawId,
                  unitPrice: game.price.toDouble(),
                  digits: game.digits,
                  drawDate: selState.selectedDate ?? "",
                  lotteryName: selState.selectedLottery?.drawName ?? "Lottery",
                  stateName: selState.selectedLottery?.stateName ?? "",
                  userType: currentUserType,
                ),
              )
              .toList(),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildEmptyGames(double Function(double) s) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: s(60)),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              size: s(64),
              color: const Color(0xFF313038),
            ),
            SizedBox(height: s(16)),
            Text(
              "No Active Games",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: s(18),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: s(8)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s(40)),
              child: Text(
                "There are currently no digit games available for this selection. Please try another lottery or check back later.",
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  color: const Color(0xFF9F9F9F),
                  fontSize: s(14),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
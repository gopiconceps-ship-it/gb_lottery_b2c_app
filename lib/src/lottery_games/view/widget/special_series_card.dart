import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:google_fonts/google_fonts.dart';

class SpecialSeriesCard extends StatefulWidget {
  final dynamic game;
  final dynamic lottery;
  final double Function(double) s;
  final Function(int)? onCartChanged;
  final Function(SelectedLotteryNumber)? onRemove;
  final Function(List<SelectedLotteryNumber>) onAdd;

  const SpecialSeriesCard({
    super.key,
    required this.game,
    required this.lottery,
    required this.s,
    required this.onAdd,
    this.onCartChanged,
    this.onRemove,
  });

  @override
  State<SpecialSeriesCard> createState() => _SpecialSeriesCardState();
}

class _SpecialSeriesCardState extends State<SpecialSeriesCard> {
  List<SelectedLotteryNumber> cartLotteryItems = [];
  bool _generatedInitial = false;
  bool isCustomizing = false;
  bool _customerAutoAddDone = false;
  bool _myselfAutoAddDone = false;

  /// Dynamic length: 1 alpha + numeric digits
  late List<String> selectedNumbers;

  @override
  void initState() {
    super.initState();
    final int numericDigits = (widget.game.digits as num).toInt();
    selectedNumbers = List.generate(
      numericDigits + 1,
      (index) => index == 0 ? "A" : "0",
    );

    if (!_generatedInitial) {
      _generatedInitial = true;
    }
  }

  double s(double value) => widget.s(value);

  /// Generate Random Ticket formatted as PREFIX-NUMBER
  String generateTicket() {
    final random = Random();
    final serialPrefix = widget.game.serialPrefix;

    String firstAlpha = "M";
    String secondAlpha = "A";

    try {
      if (serialPrefix?['box1']?['type'] == "locked") {
        firstAlpha = serialPrefix['box1']['value']?.toString() ?? "M";
      }

      if (serialPrefix?['box2']?['type'] == "user_alpha") {
        String from = serialPrefix['box2']['from']?.toString() ?? "A";
        String to = serialPrefix['box2']['to']?.toString() ?? "M";

        int start = from.codeUnitAt(0);
        int end = to.codeUnitAt(0);

        secondAlpha = String.fromCharCode(
          start + random.nextInt(end - start + 1),
        );
      }
    } catch (e) {
      debugPrint("Ticket Generate Error: $e");
    }

    final int numericDigits = (widget.game.digits as num).toInt();
    final numbers = List.generate(
      numericDigits,
      (_) => random.nextInt(10).toString(),
    ).join();

    return "$firstAlpha$secondAlpha-$numbers";
  }

  void notifyCartCount() {
    widget.onCartChanged?.call(
      context.read<LotteryCartBloc>().state.items.length,
    );
  }

  /// Generate Multiple Tickets
  void generateTickets(int count, {LotterySelectionState? customState}) {
    final selState = customState ?? context.read<LotterySelectionBloc>().state;
    List<SelectedLotteryNumber> items = [];

    for (int i = 0; i < count; i++) {
      final generatedSeriesNumber = generateTicket();

      final item = SelectedLotteryNumber(
        label: generatedSeriesNumber,
        price: widget.game.price.toString(),
        quantity: 1,
        lotteryId: selState.selectedLottery?.id ?? "",
        gameId: widget.game.id,
        drawTime: selState.selectedTime ?? "",
        drawId: selState.selectedRound?.drawId ?? "",
        unitPrice: widget.game.price.toDouble(),
        digits: (widget.game.digits as num).toInt(),
        drawDate: selState.selectedDate ?? "",
        lotteryName: selState.selectedLottery?.drawName ?? "",
        stateName: selState.selectedLottery?.stateName ?? "",

        userType: selState.selectedType.toLowerCase(),
      );

      items.add(item);
    }

    setState(() {
      cartLotteryItems.addAll(items);
    });

    widget.onAdd(items);
  }

  /// Add Single Ticket
  void addSingleTicket() {
    final selState = context.read<LotterySelectionBloc>().state;
    final generatedSeriesNumber = generateTicket();

    final item = SelectedLotteryNumber(
      label: generatedSeriesNumber,
      price: widget.game.price.toString(),
      quantity: 1,
      lotteryId: selState.selectedLottery?.id ?? "",
      gameId: widget.game.id,
      drawTime: selState.selectedTime ?? "",
      drawId: selState.selectedRound?.drawId ?? "",
      unitPrice: widget.game.price.toDouble(),
      digits: (widget.game.digits as num).toInt(),
      drawDate: selState.selectedDate ?? "",
      lotteryName: selState.selectedLottery?.drawName ?? "",
      stateName: selState.selectedLottery?.stateName ?? "",

      userType: selState.selectedType.toLowerCase(),
    );

    setState(() {
      cartLotteryItems.add(item);
      final int numericDigits = (widget.game.digits as num).toInt();
      selectedNumbers = List.generate(
        numericDigits + 1,
        (index) => index == 0 ? "A" : "0",
      );
      isCustomizing = false;
    });

    widget.onAdd([item]);
  }

  /// Clear All
  void clearAllTickets() {
    final cartBloc = context.read<LotteryCartBloc>();
    cartBloc.add(ClearCart());

    setState(() {
      cartLotteryItems.clear();
    });

    notifyCartCount();
  }

  void toggleCustomize() {
    setState(() {
      isCustomizing = !isCustomizing;
    });
  }

  String getLockedPrefix() {
    try {
      final serialPrefix = widget.game.serialPrefix;
      if (serialPrefix == null) return "";
      final box1 = serialPrefix['box1'];
      if (box1 == null) return "";
      if (box1['type'] == "locked") {
        return box1['value']?.toString() ?? "";
      }
      return "";
    } catch (e) {
      debugPrint("Locked Prefix Error: $e");
      return "";
    }
  }

  void _openNumberPicker(int tappedIndex) {
    final serialPrefix = widget.game.serialPrefix;

    String from = "A";
    String to = "Z";

    try {
      if (serialPrefix?['box2']?['type'] == "user_alpha") {
        from = serialPrefix['box2']['from']?.toString() ?? "A";
        to = serialPrefix['box2']['to']?.toString() ?? "Z";
      }
    } catch (e) {
      debugPrint("Alpha Range Error: $e");
    }

    final int start = from.codeUnitAt(0);
    final int end = to.codeUnitAt(0);

    final letters = List.generate(
      end - start + 1,
      (i) => String.fromCharCode(start + i),
    );
    final numbers = List.generate(10, (i) => i.toString());

    List<String> tempValues = List.from(selectedNumbers);

    final controllers = List.generate(selectedNumbers.length, (i) {
      int initialIndex;
      if (i == 0) {
        initialIndex = letters.contains(tempValues[i])
            ? letters.indexOf(tempValues[i])
            : 0;
      } else {
        initialIndex = numbers.contains(tempValues[i])
            ? numbers.indexOf(tempValues[i])
            : 0;
      }
      return FixedExtentScrollController(initialItem: initialIndex);
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setBottomState) {
            return Container(
              height: s(480),
              padding: EdgeInsets.symmetric(vertical: s(20), horizontal: s(25)),
              decoration: BoxDecoration(
                color: const Color(0xFF24232A),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(s(24)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Select your number",
                            style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontSize: s(18),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: s(4)),
                          Text(
                            "Please select ${selectedNumbers.length} values",
                            style: GoogleFonts.dmSans(
                              color: Colors.white38,
                              fontSize: s(11),
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedNumbers = List.from(tempValues);
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          width: s(100),
                          height: s(42),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(s(10)),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFC9B458), Color(0xFFDFC55C)],
                            ),
                          ),
                          child: Text(
                            "Confirm",
                            style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: s(20)),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Divider(color: Colors.white12, thickness: 1),
                            SizedBox(height: s(54)),
                            const Divider(color: Colors.white12, thickness: 1),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(selectedNumbers.length, (
                            index,
                          ) {
                            return Container(
                              width: s(36),
                              height: s(42),
                              decoration: BoxDecoration(
                                color: const Color(0xFF34333B),
                                borderRadius: BorderRadius.circular(s(8)),
                              ),
                            );
                          }),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(selectedNumbers.length, (
                            index,
                          ) {
                            final isAlpha = index == 0;
                            final data = isAlpha ? letters : numbers;
                            return SizedBox(
                              width: s(36),
                              child: ListWheelScrollView.useDelegate(
                                controller: controllers[index],
                                itemExtent: s(50),
                                diameterRatio: 1.2,
                                perspective: 0.003,
                                physics: const FixedExtentScrollPhysics(),
                                onSelectedItemChanged: (value) {
                                  setBottomState(() {
                                    tempValues[index] = data[value];
                                  });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  childCount: data.length,
                                  builder: (context, i) {
                                    final isSelected =
                                        tempValues[index] == data[i];
                                    return Center(
                                      child: Text(
                                        data[i],
                                        style: GoogleFonts.dmSans(
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.white24,
                                          fontSize: s(17),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LotterySelectionBloc, LotterySelectionState>(
          listenWhen: (prev, curr) =>
    
              (prev.status != curr.status &&
                  curr.status == LotterySelectionStatus.success),
          listener: (context, state) {
            if (state.status != LotterySelectionStatus.success ||
                state.selectedRound == null)
              return;

   
          },
        ),
      ],
      child: BlocBuilder<LotteryCartBloc, LotteryCartState>(
        builder: (context, cartState) {
          final selectionState = context.watch<LotterySelectionBloc>().state;
          // Find items belonging to this game only
          final blocCartItems = cartState.items
              .where((item) => item.gameId == widget.game.id)
              .toList();

          return Column(
            children: [
              /// 1. TOP CARD (Draw Info & Results)
              Container(
                width: s(343),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(8)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFDFC55C).withOpacity(0.6),
                      const Color(0xFF24232A),
                    ],
                  ),
                ),
                padding: EdgeInsets.all(s(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (widget.game.name ?? "ONLINE- ONLY")
                                  .toUpperCase(),
                              style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: s(14),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              widget.lottery?.drawName ?? "NO.OA-1454",
                              style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: s(12),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "DRAW TIME",
                              style: GoogleFonts.dmSans(
                                color: Colors.white70,
                                fontSize: s(12),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.dmSans(
                                  fontSize: s(11),
                                  fontWeight: FontWeight.w500,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        selectionState.selectedDate ??
                                        "Select Date",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  TextSpan(
                                    text: " | ",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        selectionState.selectedTime ??
                                        "Select Time",
                                    style: const TextStyle(
                                      color: Color(0xFFDFC55C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: s(319),
                      margin: EdgeInsets.only(top: s(13)),
                      padding: EdgeInsets.symmetric(vertical: s(10)),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1B20),
                        borderRadius: BorderRadius.circular(s(6)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Last Jackpot Outcome :",
                            style: GoogleFonts.dmSans(
                              color: const Color(0xFF9F9F9F),
                              fontSize: s(12),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: s(8)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: s(10)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: ["O", "M", "1", "0", "5", "2", "7", "3"]
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) => _buildOutcomeCircle(
                                      entry.value,
                                      s,
                                      isLast: entry.key == 7,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: s(20)),

              /// 2. MIDDLE CARD (Shopping Cart)
              Container(
                width: s(343),
                decoration: BoxDecoration(
                  color: const Color(0xFF24232A),
                  borderRadius: BorderRadius.circular(s(8)),
                ),
                padding: EdgeInsets.fromLTRB(s(14), s(14), s(14), s(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isCustomizing) ...[
                      SizedBox(height: s(24)),
                      _buildCustomizeSection(),
                    ],
                    SizedBox(height: s(16)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Shopping Cart (${blocCartItems.length})",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: s(14),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showDeleteDialog(context),
                          child: Transform.scale(
                            scale: 1.2,
                            child: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.white38,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: s(30)),
                    Wrap(
                      spacing: s(10),
                      runSpacing: s(12),
                      children: [
                        ...List.generate(
                          blocCartItems.length,
                          (index) => _buildCartItem(
                            blocCartItems[index].label,
                            s,
                            onRemove: () {
                              final item = blocCartItems[index];
                              final globalIndex = cartState.items.indexOf(item);
                              if (globalIndex != -1) {
                                context.read<LotteryCartBloc>().add(
                                  RemoveFromCart(globalIndex),
                                );
                              }
                            },
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (blocCartItems.isEmpty) {
                              generateTickets(5);
                            } else {
                              addSingleTicket();
                            }
                          },
                          child: _buildAddButton(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: s(12)),

              /// 3. BOTTOM ROW (Quick Picks)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => generateTickets(10),
                      child: _buildQuickPickAction("10", "Quick Picks"),
                    ),
                  ),
                  SizedBox(width: s(10)),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => generateTickets(25),
                      child: _buildQuickPickAction("25", "Quick Picks"),
                    ),
                  ),
                  SizedBox(width: s(10)),
                  Expanded(
                    child: GestureDetector(
                      onTap: toggleCustomize,
                      child: _buildCustomizeAction(),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF24232A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(8)),
          ),
          title: Text(
            "Delete",
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Please confirm you want to clear all numbers?",
            style: GoogleFonts.dmSans(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: GoogleFonts.dmSans(color: Colors.white60),
              ),
            ),
            TextButton(
              onPressed: () {
                clearAllTickets();
                Navigator.pop(context);
              },
              child: const Text(
                "Delete",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOutcomeCircle(
    String text,
    double Function(double) s, {
    bool isLast = false,
  }) {
    final bool isAlpha = RegExp(r'[A-Z]').hasMatch(text);
    return Container(
      margin: EdgeInsets.only(right: isLast ? 0 : s(8)),
      width: s(30),
      height: s(30),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isAlpha ? const Color(0xFFDFC55C) : const Color(0xFF2E6DA0),
        borderRadius: BorderRadius.circular(s(3.9)),
      ),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: s(12),
        ),
      ),
    );
  }

  Widget _buildCartItem(
    String ticket,
    double Function(double) s, {
    required VoidCallback onRemove,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: s(98),
          height: s(36),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF2F2E35),
            borderRadius: BorderRadius.circular(s(7.5)),
          ),
          child: Text(
            ticket,
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: s(11),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Positioned(
          top: -s(5),
          right: -s(5),
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: s(14),
              height: s(14),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: s(10), color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton() {
    return Container(
      width: s(98),
      height: s(36),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFA89A5F), Color(0xFFDFC55C)],
        ),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, color: Colors.white, size: s(20)),
          SizedBox(width: s(4)),
          Text(
            "Add",
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: s(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPickAction(String count, String label) {
    return Container(
      height: s(54),
      decoration: BoxDecoration(
        color: const Color(0xFF2F2E35),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (count.isNotEmpty)
            Text(
              count,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: s(14),
              ),
            ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: const Color(0xFF9F9F9F),
              fontWeight: FontWeight.w600,
              fontSize: s(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizeAction() {
    return Container(
      height: s(54),
      decoration: BoxDecoration(
        color: const Color(0xFF2F2E35),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      alignment: Alignment.center,
      child: Text(
        "Customize\nYour Tickets",
        textAlign: TextAlign.center,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: s(12),
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildCustomizeSection() {
    String lockedPrefix = getLockedPrefix();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Customize Your Tickets",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: s(15),
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  final int numericDigits = (widget.game.digits as num).toInt();
                  selectedNumbers = List.generate(
                    numericDigits + 1,
                    (index) => index == 0 ? "-" : "-",
                  );
                });
              },
              child: Container(
                width: s(72),
                height: s(34),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(8)),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  "Reset",
                  style: GoogleFonts.dmSans(
                    color: Colors.white24,
                    fontSize: s(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: s(18)),
        Row(
          children: [
            SizedBox(
              width: s(20),
              child: Text(
                lockedPrefix.isEmpty ? "O" : lockedPrefix,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: s(18),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: s(10)),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(selectedNumbers.length, (index) {
                  String value = selectedNumbers[index];
                  return GestureDetector(
                    onTap: () => _openNumberPicker(index),
                    child: Container(
                      width: s(30),
                      height: s(32),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF34333B),
                        borderRadius: BorderRadius.circular(s(4)),
                      ),
                      child: Text(
                        value,
                        style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontSize: s(16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        SizedBox(height: s(18)),
        Container(
          margin: EdgeInsets.symmetric(vertical: s(16)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Flex(
                direction: Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  (constraints.constrainWidth() / 6).floor(),
                  (index) => SizedBox(
                    width: s(3),
                    height: s(1),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white24),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Select your number",
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: s(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: s(3)),
                Text(
                  "Please select all values",
                  style: GoogleFonts.dmSans(
                    color: Colors.white38,
                    fontSize: s(11),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: !selectedNumbers.contains("-")
                  ? () {
                      final selState = context
                          .read<LotterySelectionBloc>()
                          .state;
                      final prefix = lockedPrefix + selectedNumbers[0];
                      final numbers = selectedNumbers.sublist(1).join();
                      final label = "$prefix-$numbers";

                      final item = SelectedLotteryNumber(
                        label: label,
                        price: widget.game.price.toString(),
                        quantity: 1,
                        lotteryId: selState.selectedLottery?.id ?? "",
                        gameId: widget.game.id,
                        drawTime: selState.selectedTime ?? "",
                        drawId: selState.selectedRound?.drawId ?? "",
                        unitPrice: widget.game.price.toDouble(),
                        digits: (widget.game.digits as num).toInt(),
                        drawDate: selState.selectedDate ?? "",
                        lotteryName: selState.selectedLottery?.drawName ?? "",
                        stateName: selState.selectedLottery?.stateName ?? "",
         
                        userType: selState.selectedType.toLowerCase(),
                      );

                      setState(() {
                        cartLotteryItems.add(item);
                        final int numericDigits = (widget.game.digits as num)
                            .toInt();
                        selectedNumbers = List.generate(
                          numericDigits + 1,
                          (index) => index == 0 ? "-" : "-",
                        );
                        isCustomizing = false;
                      });

                      widget.onAdd([item]);
                    }
                  : null,
              child: Opacity(
                opacity: !selectedNumbers.contains("-") ? 1 : 0.5,
                child: Container(
                  width: s(106),
                  height: s(40),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s(8)),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFC9B458), Color(0xFFDFC55C)],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: s(18)),
                      SizedBox(width: s(6)),
                      Text(
                        "Add",
                        style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontSize: s(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

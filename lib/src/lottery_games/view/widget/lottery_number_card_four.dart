import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/common/widgets/custom_success_snackbar.dart';
import 'package:google_fonts/google_fonts.dart';

class LotteryNumberCardFour extends StatefulWidget {
  final double Function(double) s;
  final String lotteryType;
  final String prize;
  final String ticketPrice;
  final List<String> letters;
  final Function(
    String label,
    List<String> values,
    bool isBox,
    int count,
    double price,
  )
  onAdd;

  const LotteryNumberCardFour({
    super.key,
    required this.s,
    this.lotteryType = "Four Digit",
    this.prize = "Win ₹200000.00",
    this.ticketPrice = "₹50.00",
    this.letters = const ["A", "B", "C", "D"],
    required this.onAdd,
    this.initialValues,
    this.initialQuantity,
  });

  final Map<String, String>? initialValues;
  final int? initialQuantity;

  @override
  State<LotteryNumberCardFour> createState() => _LotteryNumberCardFourState();
}

class _LotteryNumberCardFourState extends State<LotteryNumberCardFour> {
  List<String> dashValues = ["-", "-", "-", "-"];
  bool isQuickGuessClicked = false;
  int quantity = 1;
  bool _userHasEdited = false;
  final Map<String, int> addedCountBySelection = {};

  @override
  void initState() {
    super.initState();
    _initFromWidget();
  }

  void _initFromWidget() { 
    if (widget.initialValues != null && widget.initialValues!.isNotEmpty) {
      String combinedLetters = widget.letters.join("");
      String? val = widget.initialValues?[combinedLetters];
       if (val != null && val.length == 4) {
        dashValues = [val[0], val[1], val[2], val[3]];
        isQuickGuessClicked = true;
      } else {
        dashValues = ["-", "-", "-", "-"];
        isQuickGuessClicked = false;
      }
      quantity = widget.initialQuantity != null
          ? min(widget.initialQuantity!, 5)
          : 1;
    } else {
      dashValues = ["-", "-", "-", "-"];
      isQuickGuessClicked = false;
      quantity = 1;
    }
    
  }

  @override
  void didUpdateWidget(covariant LotteryNumberCardFour oldWidget) {
    super.didUpdateWidget(oldWidget);
     if (!_userHasEdited &&
        (widget.initialValues != oldWidget.initialValues ||
            widget.initialQuantity != oldWidget.initialQuantity)) {
      setState(() => _initFromWidget());
    }
    
  }

  void _fillRandom() {
    final random = Random();
    setState(() {
      isQuickGuessClicked = true;
       _userHasEdited = true;
      dashValues = List.generate(4, (_) => random.nextInt(10).toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleteSelection = !dashValues.contains("-");
    final s = widget.s;
    double pricePerUnit =
        double.tryParse(
          widget.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: s(12), vertical: s(8)),
      decoration: BoxDecoration(
        color: ColorPalette.backgroundDark,
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.lotteryType,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: s(11),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: s(6)),
              Text(
                widget.prize,
                style: GoogleFonts.dmSans(
                  color: const Color(0xFFCFB95D),
                  fontSize: s(11),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _quickGuessButton(s),
            ],
          ),
          _buildTicketPrice(s),
          SizedBox(height: s(8)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: widget.letters.asMap().entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: entry.key == widget.letters.length - 1 ? 0 : s(6),
                    ),
                    child: _box(entry.value, s),
                  );
                }).toList(),
              ),
              if (isQuickGuessClicked) _quantitySelector(s),
              /* Row(
                children: dashValues.asMap().entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.only(left: entry.key == 0 ? 0 : s(6)),
                    child: _box(
                      entry.value,
                      s,
                      onTap: () => _showNumberPicker(entry.key),
                    ),
                  );
                }).toList(),
              ),*/
            ],
          ),
          SizedBox(height: s(8)),
          // SizedBox(
          //   height: s(36),
          //   child: Row(
          //     children: [
          //       if (isQuickGuessClicked) _quantitySelector(s),
          //       const Spacer(),
          //       isQuickGuessClicked
          //           ? _goldActionButton("Box", s, () {
          //               final results = <String>{};
          //               void permute(List<String> a, int n) {
          //                 if (n == 1) {
          //                   results.add(a.join());
          //                   return;
          //                 }
          //                 for (int i = 0; i < n; i++) {
          //                   permute(a, n - 1);
          //                   int index = n % 2 == 0 ? i : 0;
          //                   String temp = a[index];
          //                   a[index] = a[n - 1];
          //                   a[n - 1] = temp;
          //                 }
          //               }

          //               permute(List.from(dashValues), dashValues.length);
          //               widget.onAdd(
          //                 widget.letters.join(),
          //                 results.toList(),
          //                 true,
          //                 quantity,
          //                 pricePerUnit,
          //               );
          //             })
          //           : _greyButton("Box", s),
          //       SizedBox(width: s(10)),
          //       isQuickGuessClicked
          //           ? _goldActionButton(
          //               "Add",
          //               s,
          //               () => widget.onAdd(
          //                 widget.letters.join(),
          //                 [dashValues.join()],
          //                 false,
          //                 quantity,
          //                 pricePerUnit,
          //               ),
          //             )
          //           : _greyButton("Add", s),
          //     ],
          //   ),
          // ),
          SizedBox(
            height: s(36),
            child: Row(
              children: [
                Row(
                  children: dashValues.asMap().entries.map((entry) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: entry.key == dashValues.length - 1 ? 0 : s(6),
                      ),
                      child: _box(
                        entry.value,
                        s,
                        onTap: () => _showNumberPicker(entry.key),
                      ),
                    );
                  }).toList(),
                ),
                const Spacer(),

                /// BOX BUTTON
                _goldActionButton("Box", s, () {
                  if (!isCompleteSelection) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Select 4 numbers",
                      MessageType.error,
                    );
                    return;
                  }

                  if (quantity > 5) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Maximum 5 quantity allowed for the same number",
                      MessageType.error,
                    );
                    return;
                  }

                  final currentSelection = dashValues.join();
                  final currentAddedCount =
                      addedCountBySelection[currentSelection] ?? 0;
                  if (currentAddedCount + quantity > 5) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Same number can be added maximum 5 times",
                      MessageType.error,
                    );
                    return;
                  }

                  final results = <String>{};

                  void permute(List<String> a, int n) {
                    if (n == 1) {
                      results.add(a.join());
                      return;
                    }

                    for (int i = 0; i < n; i++) {
                      permute(a, n - 1);

                      int index = n % 2 == 0 ? i : 0;
                      String temp = a[index];
                      a[index] = a[n - 1];
                      a[n - 1] = temp;
                    }
                  }

                  permute(List.from(dashValues), dashValues.length);

                  setState(() {
                    addedCountBySelection[currentSelection] =
                        currentAddedCount + quantity;
                  });

                  widget.onAdd(
                    widget.letters.join(),
                    results.toList(),
                    true,
                    quantity,
                    pricePerUnit,
                  );
                }),

                SizedBox(width: s(10)),

                /// ADD BUTTON
                _goldActionButton("Add", s, () {
                  if (!isCompleteSelection) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Select 4 numbers",
                      MessageType.error,
                    );
                    return;
                  }

                  if (quantity > 5) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Maximum 5 quantity allowed for the same number",
                      MessageType.error,
                    );
                    return;
                  }

                  final currentSelection = dashValues.join();
                  final currentAddedCount =
                      addedCountBySelection[currentSelection] ?? 0;
                  if (currentAddedCount + quantity > 5) {
                    CustomSuccessSnackbar.show(
                      context,
                      "Same number can be added maximum 5 times",
                      MessageType.error,
                    );
                    return;
                  }

                  setState(() {
                    addedCountBySelection[currentSelection] =
                        currentAddedCount + quantity;
                  });

                  widget.onAdd(
                    widget.letters.join(),
                    [dashValues.join()],
                    false,
                    quantity,
                    pricePerUnit,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showNumberPicker(int index) {
    final s = widget.s;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF24232A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s(12)),
        ),
        contentPadding: EdgeInsets.all(s(16)),
        title: Text(
          "Select Number for ${widget.letters[index]}",
          style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: s(16),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: s(240),
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: s(8),
              crossAxisSpacing: s(8),
            ),
            itemCount: 10,
            itemBuilder: (context, i) {
              final isSelected = dashValues[index] == i.toString();
              return GestureDetector(
                onTap: () {
                   setState(() {
    dashValues[index] = i.toString();
    isQuickGuessClicked = true;
    _userHasEdited = true; // ← ADD
  });
  Navigator.pop(context);
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFDFC45C)
                        : const Color(0xFF313038),
                    borderRadius: BorderRadius.circular(s(6)),
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 1)
                        : null,
                  ),
                  child: Text(
                    i.toString(),
                    style: GoogleFonts.dmSans(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: s(16),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTicketPrice(double Function(double) s) {
    final priceStr = widget.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), '');
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '₹ ',
            style: GoogleFonts.dmSans(
              color: const Color(0xFFDFC45C),
              fontSize: s(11),
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: priceStr,
            style: GoogleFonts.dmSans(
              color: const Color(0xFFDFC45C),
              fontSize: s(12),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(String text, double Function(double) s, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: s(36),
        height: s(36),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF313038),
          borderRadius: BorderRadius.circular(s(6)),
        ),
        child: Text(
          text,
          style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: s(12),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _quickGuessButton(double Function(double) s) {
    return GestureDetector(
      onTap: _fillRandom,
      child: Container(
        width: s(92),
        height: s(36),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF313038),
          borderRadius: BorderRadius.circular(s(6)),
        ),
        child: Text(
          'Quick Guess',
          style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(12)),
        ),
      ),
    );
  }

  Widget _quantitySelector(double Function(double) s) {
    return Container(
      width: s(96),
      height: s(34),
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () => setState(() => quantity = max(1, quantity - 1)),
            child: const Text(
              "-",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          Text(
            "$quantity",
            style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(14)),
          ),
          GestureDetector(
            onTap: () {
              if (quantity >= 5) {
                CustomSuccessSnackbar.show(
                  context,
                  "Maximum 5 quantity allowed for the same number",
                  MessageType.error,
                );
                return;
              }
              setState(() => quantity++);
            },
            child: const Text(
              "+",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goldActionButton(
    String text,
    double Function(double) s,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: s(42),
        height: s(34),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
          ),
          borderRadius: BorderRadius.circular(s(6)),
        ),
        child: Text(
          text,
          style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: s(14),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _greyButton(String text, double Function(double) s) {
    return Container(
      width: s(42),
      height: s(34),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          color: Colors.white.withOpacity(0.5),
          fontSize: s(14),
        ),
      ),
    );
  }
}

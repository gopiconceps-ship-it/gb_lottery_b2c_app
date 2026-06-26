import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:google_fonts/google_fonts.dart';

class LotteryNumberCard extends StatefulWidget {
  final double Function(double) s;
  final List<String> letters;
  final String prize;
  final String ticketPrice;
  final String gameType;
  final Map<String, String>? initialValues;
  final int? initialQuantity;
  final Function(
    String letter,
    List<String> values,
    int count,
    double pricePerUnit,
  )
  onAdd;

  const LotteryNumberCard({
    super.key,
    this.letters = const ["A", "B", "C"],
    this.prize = "Win ₹1000.00",
    this.ticketPrice = "₹10.00",
    this.gameType = "Single Digit",
    required this.s,
    required this.onAdd,
    this.initialValues,
    this.initialQuantity,
  });

  @override
  State<LotteryNumberCard> createState() => _LotteryNumberCardState();
}

class _LotteryNumberCardState extends State<LotteryNumberCard> {
  late List<String> dashValues;
  late List<int> quantities;
  bool isQuickGuessClicked = false;
   bool _userHasEdited = false;

  @override
  void initState() {
    super.initState();
    _initFromWidget();
  }

  void _initFromWidget() {
    dashValues = List.generate(widget.letters.length, (i) {
      return widget.initialValues?[widget.letters[i]] ?? "-";
    });
    quantities = List.generate(widget.letters.length, (i) {
      return (widget.initialValues?.containsKey(widget.letters[i]) ?? false)
          ? (widget.initialQuantity ?? 1)
          : 1;
    });

  isQuickGuessClicked =
        widget.initialValues != null && widget.initialValues!.isNotEmpty;
  }

  @override
void didUpdateWidget(covariant LotteryNumberCard oldWidget) {
  super.didUpdateWidget(oldWidget);
  // ✅ Only this block — guarded by _userHasEdited
  if (!_userHasEdited &&
      (widget.initialValues != oldWidget.initialValues ||
          widget.initialQuantity != oldWidget.initialQuantity)) {
    setState(() => _initFromWidget());
  }
}

  void fillRandomDashes() {
    final random = Random();
    setState(() {
      isQuickGuessClicked = true;
      for (int i = 0; i < dashValues.length; i++) {
        dashValues[i] = random.nextInt(10).toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(12)),
      decoration: BoxDecoration(
        color: ColorPalette.backgroundDark,
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.gameType,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: s(12),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: s(6)),
              Text(
                widget.prize,
                style: GoogleFonts.dmSans(
                  color: const Color(0xFFCFB95D),
                  fontSize: s(12),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              _quickGuessButton(s),
            ],
          ),
          SizedBox(height: s(2)),
          _buildTicketPrice(s),
          SizedBox(height: s(13)),
          ...List.generate(
            widget.letters.length,
            (index) => _buildRow(index, s),
          ),
        ],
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

  Widget _buildRow(int index, double Function(double) s) {
    return Padding(
      padding: EdgeInsets.only(bottom: s(10)),
      child: Row(
        children: [
          _box(widget.letters[index], s),
          SizedBox(width: s(10)),
          _box(dashValues[index], s, onTap: () => _showNumberPicker(index)),
          const Spacer(),
          if (isQuickGuessClicked) ...[
            _quantitySelector(index, s),
            SizedBox(width: s(8)),
            _goldAddButton(index, s),
          ] else ...[
            _greyAddButton(s),
          ],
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
                behavior: HitTestBehavior.opaque,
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

  Widget _box(String text, double Function(double) s, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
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
            fontSize: s(14),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _quickGuessButton(double Function(double) s) {
    return GestureDetector(
      onTap: fillRandomDashes,
      behavior: HitTestBehavior.opaque,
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

  Widget _quantitySelector(int index, double Function(double) s) {
    return Container(
      width: s(84),
      height: s(34),
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () => setState(
              () => quantities[index] = max(1, quantities[index] - 1),
            ),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: const Text(
                "-",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
          Text(
            "${quantities[index]}",
            style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(14)),
          ),
          GestureDetector(
            onTap: () => setState(() => quantities[index]++),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: const Text(
                "+",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goldAddButton(int index, double Function(double) s) {
    return GestureDetector(
      onTap: () {
        if (dashValues[index] == "-") return;
        double price =
            double.tryParse(
              widget.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0.0;
        widget.onAdd(
          widget.letters[index],
          [dashValues[index]],
          quantities[index],
          price,
        );
      },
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
          "Add",
          style: GoogleFonts.dmSans(
            color: Colors.white,
            fontSize: s(14),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _greyAddButton(double Function(double) s) {
    return Container(
      width: s(42),
      height: s(34),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Text(
        "Add",
        style: GoogleFonts.dmSans(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: s(14),
        ),
      ),
    );
  }
}

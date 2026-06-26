import 'package:gb_lottery/src/common/widgets/custom_success_snackbar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class LotteryNumberCardDouble extends StatefulWidget {
  final double Function(double) s;
  final String lotteryType;
  final String prize;
  final String ticketPrice;
  final List<List<String>> rows;
  final Function(
    String letter,
    List<String> values,
    int count,
    double pricePerUnit,
  )
  onAdd;

  const LotteryNumberCardDouble({
    super.key,
    required this.s,
    required this.lotteryType,
    required this.prize,
    required this.ticketPrice,
    required this.rows,
    required this.onAdd,
    this.initialValues,
    this.initialQuantity,
  });

  final Map<String, String>? initialValues;
  final int? initialQuantity;

  @override
  State<LotteryNumberCardDouble> createState() =>
      _LotteryNumberCardDoubleState();
}

class _LotteryNumberCardDoubleState extends State<LotteryNumberCardDouble> {
  late List<List<String>> dashValues;
  late List<int> quantities;
  bool isQuickGuessClicked = false;
  bool _userHasEdited = false; 

 @override
  void initState() {
    super.initState();
    _initFromWidget();
  }

  void _initFromWidget() {
    dashValues = List.generate(widget.rows.length, (i) {
      String combinedLetters = widget.rows[i].join("");
      String? val = widget.initialValues?[combinedLetters];
      if (val != null && val.length == 2) return [val[0], val[1]];
      return ["-", "-"];
    });
    quantities = List.generate(widget.rows.length, (i) {
      String combinedLetters = widget.rows[i].join("");
      return (widget.initialValues?.containsKey(combinedLetters) ?? false)
          ? (widget.initialQuantity ?? 1)
          : 1;
    });
    isQuickGuessClicked =
        widget.initialValues != null && widget.initialValues!.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant LotteryNumberCardDouble oldWidget) {
    super.didUpdateWidget(oldWidget);
 if (!_userHasEdited &&
        (widget.initialValues != oldWidget.initialValues ||
            widget.initialQuantity != oldWidget.initialQuantity)) {
      setState(() => _initFromWidget());
    }
  }

  Widget _box(String text, {Color? color, VoidCallback? onTap}) {
    final s = widget.s;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: s(34),
        height: s(34),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: color ?? const Color(0xFF313038),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(6)),
          ),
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

  void _showNumberPicker(int rowIndex, int colIndex) {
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
          "Select Number for ${widget.rows[rowIndex][colIndex]}",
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
              final isSelected = dashValues[rowIndex][colIndex] == i.toString();
              return GestureDetector(
                onTap: () {
                  setState(() {
                    dashValues[rowIndex][colIndex] = i.toString();
                    isQuickGuessClicked = true;
                     _userHasEdited = true;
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

  Widget _goldAddButton(int rowIndex) {
    final s = widget.s;
    return GestureDetector(
      onTap: () {
        String combinedValues = dashValues[rowIndex].join("");
        if (combinedValues.contains("-")) {
          CustomSuccessSnackbar.show(
            context,
            "Select 2 numbers must",
            MessageType.error,
          );
          return;
        }
        double unitPrice =
            double.tryParse(
              widget.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0.0;
        String combinedLetters = widget.rows[rowIndex].join("");
        if (combinedValues.contains("-")) return;
        widget.onAdd(
          combinedLetters,
          [combinedValues],
          quantities[rowIndex],
          unitPrice,
        );
      },
      child: Container(
        width: s(42),
        height: s(34),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(6)),
          ),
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

  Widget _quantitySelector(int index) {
    final s = widget.s;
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
            child: const Text(
              "-",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          Text(
            "${quantities[index]}",
            style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(14)),
          ),
          GestureDetector(
            onTap: () => setState(() => quantities[index]++),
            child: const Text(
              "+",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRow(int rowIndex, List<String> letters) {
    final s = widget.s;
    return Row(
      children: [
        for (var letter in letters) ...[_box(letter), SizedBox(width: s(8))],
        _box(
          dashValues[rowIndex][0],
          onTap: () => _showNumberPicker(rowIndex, 0),
        ),
        SizedBox(width: s(8)),
        _box(
          dashValues[rowIndex][1],
          onTap: () => _showNumberPicker(rowIndex, 1),
        ),
        const Spacer(),
        if (isQuickGuessClicked) ...[
          _quantitySelector(rowIndex),
          SizedBox(width: s(6)),
          _goldAddButton(rowIndex),
        ] else ...[
          Container(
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
          ),
        ],
      ],
    );
  }

  void fillRandomDashes() {
    final random = Random();
    setState(() {
      isQuickGuessClicked = true;
      _userHasEdited = true; 
      for (int i = 0; i < dashValues.length; i++) {
        dashValues[i][0] = random.nextInt(10).toString();
        dashValues[i][1] = random.nextInt(10).toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(12)),
      decoration: ShapeDecoration(
        color: const Color(0xFF24232A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s(8)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.lotteryType,
                style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(12)),
              ),
              SizedBox(width: s(6)),
              Text(
                widget.prize,
                style: GoogleFonts.dmSans(
                  color: const Color(0xFFCFB95D),
                  fontSize: s(12),
                ),
              ),
              const Spacer(),
              _quickGuessButton(s),
            ],
          ),
          SizedBox(height: s(2)),
          _buildTicketPrice(s),
          SizedBox(height: s(13)),
          for (int i = 0; i < widget.rows.length; i++) ...[
            buildRow(i, widget.rows[i]),
            SizedBox(height: s(10)),
          ],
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

  Widget _quickGuessButton(double Function(double) s) {
    return GestureDetector(
      onTap: fillRandomDashes,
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
}

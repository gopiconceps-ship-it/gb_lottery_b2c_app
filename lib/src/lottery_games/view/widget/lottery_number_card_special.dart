import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:google_fonts/google_fonts.dart';

class LotteryNumberCardSpecial extends StatefulWidget {
  final double Function(double) s;
  final Map<String, dynamic> serialPrefix;
  final String prize;
  final String ticketPrice;
  final String gameType;
  final int digits;
  final Map<String, String>? initialValues;
  final int? initialQuantity;
  final Function(
    String label,
    List<String> values,
    int count,
    double pricePerUnit,
  )
  onAdd;

  const LotteryNumberCardSpecial({
    super.key,
    required this.serialPrefix,
    this.prize = "Win ₹1000.00",
    this.ticketPrice = "₹10.00",
    this.gameType = "Special Series",
    required this.s,
    required this.onAdd,
    required this.digits,
    this.initialValues,
    this.initialQuantity,
  });

  @override
  State<LotteryNumberCardSpecial> createState() =>
      _LotteryNumberCardSpecialState();
}

class _LotteryNumberCardSpecialState extends State<LotteryNumberCardSpecial> {
  late Map<String, String> prefixValues;
  late List<String> numberValues;
  late int quantity;
  bool isQuickGuessClicked = false;

  @override
  void initState() {
    super.initState();
    prefixValues = {};
    widget.serialPrefix.forEach((key, config) {
      if (config['type'] == 'locked') {
        prefixValues[key] = config['value']?.toString() ?? "";
      } else {
        prefixValues[key] = widget.initialValues?[key] ?? "-";
      }
    });

    numberValues = List.generate(
      widget.digits,
      (i) => widget.initialValues?['number_$i'] ?? "-",
    );
    quantity = widget.initialQuantity ?? 1;

    if (widget.initialValues != null && widget.initialValues!.isNotEmpty) {
      isQuickGuessClicked = true;
    }
  }

  void fillRandom() {
    final random = Random();
    setState(() {
      isQuickGuessClicked = true;
      widget.serialPrefix.forEach((key, config) {
        if (config['type'] == 'user_alpha') {
          final from = config['from']?.toString() ?? "A";
          final to = config['to']?.toString() ?? "Z";
          final fromChar = from.codeUnitAt(0);
          final toChar = to.codeUnitAt(0);
          final randomChar = String.fromCharCode(
            fromChar + random.nextInt(toChar - fromChar + 1),
          );
          prefixValues[key] = randomChar;
        }
      });
      for (int i = 0; i < numberValues.length; i++) {
        numberValues[i] = random.nextInt(10).toString();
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
          _buildSpecialRow(s),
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

  Widget _buildSpecialRow(double Function(double) s) {
    List<Widget> rowChildren = [];

    // Sort boxes by key name (box1, box2, ...)
    final sortedKeys = widget.serialPrefix.keys.toList()..sort();

    for (final key in sortedKeys) {
      final config = widget.serialPrefix[key];
      final isLocked = config['type'] == 'locked';

      rowChildren.add(
        _box(
          prefixValues[key]!,
          s,
          onTap: isLocked
              ? null
              : () => _showAlphaPicker(key, config['from'], config['to']),
          isLocked: isLocked,
        ),
      );
      rowChildren.add(SizedBox(width: s(6)));
    }

    // Add numeric digit boxes
    for (int i = 0; i < widget.digits; i++) {
      rowChildren.add(
        _box(numberValues[i], s, onTap: () => _showNumberPicker(i)),
      );
      if (i < widget.digits - 1) rowChildren.add(SizedBox(width: s(4)));
    }

    rowChildren.add(const Spacer());

    if (isQuickGuessClicked) {
      rowChildren.add(_quantitySelector(s));
      rowChildren.add(SizedBox(width: s(8)));
      rowChildren.add(_goldAddButton(s));
    } else {
      rowChildren.add(_greyAddButton(s));
    }

    return Row(children: rowChildren);
  }

  void _showAlphaPicker(String key, String from, String to) {
    final s = widget.s;
    final fromChar = from.codeUnitAt(0);
    final toChar = to.codeUnitAt(0);
    final List<String> options = List.generate(
      toChar - fromChar + 1,
      (i) => String.fromCharCode(fromChar + i),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF24232A),
        title: Text(
          "Select Prefix",
          style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(16)),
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
            itemCount: options.length,
            itemBuilder: (context, i) {
              final isSelected = prefixValues[key] == options[i];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    prefixValues[key] = options[i];
                    isQuickGuessClicked = true;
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
                  ),
                  child: Text(
                    options[i],
                    style: GoogleFonts.dmSans(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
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

  void _showNumberPicker(int index) {
    final s = widget.s;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF24232A),
        title: Text(
          "Select Number",
          style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(16)),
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
              final isSelected = numberValues[index] == i.toString();
              return GestureDetector(
                onTap: () {
                  setState(() {
                    numberValues[index] = i.toString();
                    isQuickGuessClicked = true;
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
                  ),
                  child: Text(
                    i.toString(),
                    style: GoogleFonts.dmSans(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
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

  Widget _box(
    String text,
    double Function(double) s, {
    VoidCallback? onTap,
    bool isLocked = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: s(36),
        height: s(36),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isLocked ? const Color(0xFF1E1D24) : const Color(0xFF313038),
          borderRadius: BorderRadius.circular(s(6)),
          border: isLocked
              ? Border.all(color: Colors.white24, width: 0.5)
              : null,
        ),
        child: Text(
          text,
          style: GoogleFonts.dmSans(
            color: isLocked ? Colors.white70 : Colors.white,
            fontSize: s(14),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _quickGuessButton(double Function(double) s) {
    return GestureDetector(
      onTap: fillRandom,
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

  Widget _quantitySelector(double Function(double) s) {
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
            onTap: () => setState(() => quantity = max(1, quantity - 1)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "-",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
          Text(
            "$quantity",
            style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(14)),
          ),
          GestureDetector(
            onTap: () => setState(() => quantity++),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "+",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goldAddButton(double Function(double) s) {
    return GestureDetector(
      onTap: () {
        if (numberValues.any((v) => v == "-")) return;
        // Check if all prefix boxes are filled
        if (prefixValues.values.any((v) => v == "-")) return;

        final prefixString = prefixValues.values.join();
        final numberString = numberValues.join();
        double price =
            double.tryParse(
              widget.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0.0;

        widget.onAdd(prefixString, [numberString], quantity, price);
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
          color: Colors.white.withOpacity(0.5),
          fontSize: s(14),
        ),
      ),
    );
  }
}

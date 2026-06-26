import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:google_fonts/google_fonts.dart';

class LotteryInfoCard extends StatefulWidget {
  final double Function(double) s;
  final LotteryModel? lottery;
  final String? drawTime;
  final String? drawDate;
  final String? drawId;

  const LotteryInfoCard({
    super.key,
    required this.s,
    this.lottery,
    this.drawTime,
    this.drawDate,
    this.drawId,
  });

  @override
  State<LotteryInfoCard> createState() => _LotteryInfoCardState();
}

class _LotteryInfoCardState extends State<LotteryInfoCard> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(LotteryInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lottery?.id != widget.lottery?.id ||
        oldWidget.drawTime != widget.drawTime) {
      _calculateRemainingTime();
    }
  }

  void _startTimer() {
    _calculateRemainingTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _calculateRemainingTime();
        });
      }
    });
  }

  void _calculateRemainingTime() {
    if (widget.lottery == null) return;

    final now = DateTime.now();
    DateTime? drawDateTime;
    String? selectedTime =
        widget.drawTime ??
        (widget.lottery!.drawTimes.isNotEmpty
            ? widget.lottery!.drawTimes.first
            : null);

    final dateStr = widget.drawDate ?? widget.lottery?.drawDate;
    if (dateStr != null && dateStr.isNotEmpty) {
      try {
        drawDateTime = DateTime.parse(dateStr);
        if (selectedTime != null) {
          final timeParts = selectedTime.split(':');
          if (timeParts.length == 2) {
            drawDateTime = DateTime(
              drawDateTime.year,
              drawDateTime.month,
              drawDateTime.day,
              int.tryParse(timeParts[0]) ?? 0,
              int.tryParse(timeParts[1]) ?? 0,
            );
          }
        }
      } catch (e) {}
    } else if (selectedTime != null) {
      final parts = selectedTime.split(':');
      if (parts.length == 2) {
        drawDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          int.tryParse(parts[0]) ?? 0,
          int.tryParse(parts[1]) ?? 0,
        );
        if (drawDateTime.isBefore(now)) {
          drawDateTime = drawDateTime.add(const Duration(days: 1));
        }
      }
    }

    if (drawDateTime != null) {
      _remainingTime = drawDateTime.difference(now);
      if (_remainingTime.isNegative) _remainingTime = Duration.zero;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final hours = _remainingTime.inHours.toString().padLeft(2, '0');
    final minutes = (_remainingTime.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remainingTime.inSeconds % 60).toString().padLeft(2, '0');

    final sortedDigits =
        (widget.lottery?.games.map((g) => g.digits).toSet().toList() ?? [])
          ..sort((a, b) => b.compareTo(a));

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: s(120)),
      padding: EdgeInsets.fromLTRB(s(12), s(11), s(12), s(12)),
      decoration: BoxDecoration(
        color: ColorPalette.backgroundDark,
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.lottery?.drawName ?? "Select Lottery",
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: s(14),
                      fontWeight: FontWeight.w400,
                      height: 1.3,
                      letterSpacing: -0.14,
                    ),
                  ),
                  SizedBox(height: s(2)),
                  Text(
                    widget.drawDate ??
                        widget.lottery?.drawDate ??
                        (widget.lottery != null ? "Daily Draw" : "---"),
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF9F9F9F),
                      fontSize: s(12),

                      height: 1.3,
                    ),
                  ),
                  if (widget.drawId != null && widget.drawId!.isNotEmpty) ...[
                    SizedBox(height: s(2)),
                    Text(
                      "Draw ID: ${widget.drawId}",
                      style: GoogleFonts.dmSans(
                        color: const Color(0xFFDFC45C).withOpacity(0.8),
                        fontSize: s(11),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  SizedBox(height: s(15)),

                  // REPLACE this block inside build()

                  // WITH THIS (overflow fix)
                  // Wrap(
                  //   spacing: s(6),
                  //   runSpacing: s(6),
                  //   children: sortedDigits.map((d) {
                  //     return _numberBox(d.toString(), s);
                  //   }).toList(),
                  // ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s(9)),
              child: VerticalDivider(
                color: Colors.white.withOpacity(0.2),
                thickness: 1,
                width: 1,
              ),
            ),
            SizedBox(
              width: s(104),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(height: s(6)),
                  Text(
                    "Time remaining",
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: s(12),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: s(6)),
                  _timerDisplay("$hours : $minutes : $seconds", s),
                  SizedBox(height: s(8)),
                  Text(
                    widget.drawTime ??
                        (widget.lottery?.drawTimes.isNotEmpty == true
                            ? widget.lottery!.drawTimes.first
                            : "--:--"),
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFFDFC45C),
                      fontSize: s(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // OPTIONAL: if box size still large, reduce width in _numberBox()

  Widget _numberBox(String num, double Function(double) s) {
    return Container(
      width: s(34),
      height: s(34),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Text(
        num,
        textAlign: TextAlign.center,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: s(13),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _timerDisplay(String time, double Function(double) s) {
    return Container(
      width: s(104),
      height: s(36),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(6)),
      ),
      child: Text(
        time,
        textAlign: TextAlign.center,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: s(14),
          fontWeight: FontWeight.w500,
          height: 1.0,
        ),
      ),
    );
  }
}

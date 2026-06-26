import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:go_router/go_router.dart';

class OtpLayout extends StatefulWidget {
  const OtpLayout({super.key});

  @override
  State<OtpLayout> createState() => _OtpLayoutState();
}

class _OtpLayoutState extends State<OtpLayout> {
  int _seconds = 15;
  Timer? _timer;
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel(); // âœ… FIX CRASH
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds > 0)
        setState(() => _seconds--);
      else
        _timer?.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 336), // âœ… responsive
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF24232A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLogo(),

            SizedBox(height: 14.93),

            Text(
              'Enter 6-digit code sent to your Phone',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.07,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w400,
                height: 1.43,
                letterSpacing: 0.13,
              ),
            ),

            SizedBox(height: 14.93),

            _buildPhoneBanner(),

            SizedBox(height: 14.93),

            _buildOtpGrid(),

            SizedBox(height: 14.93),

            _buildResendRow(),

            SizedBox(height: 14.93),

            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 59.73,
      height: 59.73,
      decoration: const BoxDecoration(
        color: Color(0xFFF3F5F4),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Image.asset(
        "assets/images/payment_icon/paytm-icon1.png",
        width: 53.51,
        height: 21.16,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildPhoneBanner() {
    return Container(
      height: 44.8,
      padding: const EdgeInsets.symmetric(horizontal: 11.2),
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(7.47),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '+91 9900887766',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.93,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w400,
                height: 1.25,
                letterSpacing: 0.15,
              ),
            ),
          ),

          Container(
            height: 26.13,
            padding: const EdgeInsets.symmetric(horizontal: 11.2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF24232A),
              borderRadius: BorderRadius.circular(3.73),
            ),
            child: Text(
              'Change',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.2,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        6,
        (i) => SizedBox(
          width: 37.33,
          height: 37.33,
          child: TextField(
            controller: _controllers[i],
            focusNode: _nodes[i],
            textAlign: TextAlign.center,
            maxLength: 1,
            keyboardType: TextInputType.number,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              counterText: "",
              filled: true,
              fillColor: const Color(0xFF313038),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7.47),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) {
              if (v.isNotEmpty && i < 5) {
                _nodes[i + 1].requestFocus();
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildResendRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Resend OTP',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11.2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.28,
          ),
        ),
        Text(
          '00:${_seconds.toString().padLeft(2, '0')}',
          style: TextStyle(
            color: Color(0xFF3CA6EA),
            fontSize: 13.07,
            letterSpacing: 0.13,
          ),
        ),
      ],
    );
  }

  // Inside otp_layout.dart

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: () {
        context.pushNamed(RouteName.paymentModePage, extra: true);
      },
      child: Container(
        width: double.infinity,
        height: 41.07,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
          ),
          borderRadius: BorderRadius.circular(7.47),
        ),
        child: Text(
          'Submit',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.93,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.15,
          ),
        ),
      ),
    );
  }
}

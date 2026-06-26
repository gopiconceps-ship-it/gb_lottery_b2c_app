import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/otp/bloc/otp_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class OtpScreen extends StatefulWidget {
  final String mobile;
  final String? otp;
  const OtpScreen({super.key, required this.mobile, this.otp});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();
  final TextEditingController referralController = TextEditingController();

  bool isCertified = true;

  final String iconOtp = "assets/images/auth/icon_otp.png";

  @override
  void initState() {
    super.initState();
    otpController.text = widget.otp ?? "123456";
    isCertified = true;
  }

  void _onVerifyPressed(BuildContext context) {
    if (otpController.text.length < 6) {
      _showError(context, "Please enter a 6-digit OTP");
    } else if (!isCertified) {
      _showError(context, "Please check the certification box");
    } else {
      context.read<OtpBloc>().add(
        VerifyOtp(otp: otpController.text, mobile: widget.mobile,
         referralCode: referralController.text.trim(),),
      );
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: theme.context.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OtpBloc>(),
      child: BlocListener<OtpBloc, OtpState>(
        listener: (context, state) async {
          if (state.status == OtpStatus.success) {
            final token = state.otpDetails?.token;
            final userId = state.otpDetails?.userId;

            print("🔥 TOKEN: $token");
            print("👤 USER ID: $userId");

            final prefs = getIt<PreferencesRepository>();
            await prefs.setPreference(Constants.store.AUTH_TOKEN, token);
            await prefs.setPreference(Constants.store.USER_ID, userId);
            
            if (state.otpDetails?.isNewUser ?? true) {
              context.go("/register");
            } else {
              context.go("/home");
            }
          } else if (state.status == OtpStatus.failure) {
            _showError(context, state.message);
          }
        },

        child: BlocBuilder<OtpBloc, OtpState>(
          builder: (context, state) {
            final isLoading = state.status == OtpStatus.loading;
            return Scaffold(
              backgroundColor: theme.context
                  .of(context)
                  .scaffoldBackgroundColor,
              body: Stack(
                children: [
                  SafeArea(
                    child: SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.18,
                                ),
                                Image.asset(iconOtp, width: 110, height: 110),
                                SizedBox(height: 32),
                                Text(
                                  "Enter your OTP",
                                  style: TextStyle(
                                    color: theme.context
                                        .of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.color,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 12),
                                SizedBox(
                                  width: 293,
                                  child: Text(
                                    "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s",
                                    textAlign: TextAlign.center,

                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily:
                                          GoogleFonts.inter().fontFamily,
                                      fontWeight: FontWeight.w500,
                                      height: 1.43,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32),
                                _buildOtpField(context),
                                SizedBox(height: 20),

_buildReferralField(context),
                                SizedBox(height: 13),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: SizedBox(
                                    width: 293,
                                    child: Text(
                                      "Enter the 6 digit OTP you received in your phone",
                                      style: TextStyle(
                                        color: theme.context
                                            .of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color,
                                        fontSize: 14,
                                        height: 1.37,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32),
                                // Row(
                                //   children: [
                                //     InkWell(
                                //       onTap: () {
                                //         setState(() {
                                //           isCertified = !isCertified;
                                //         });
                                //       },
                                //       child: Container(
                                //         height: 20,
                                //         width: 20,
                                //         decoration: BoxDecoration(
                                //           border: Border.all(
                                //             color: theme.context.of(context).dividerColor,
                                //             width: 1.5,
                                //           ),
                                //           borderRadius: BorderRadius.circular(
                                //             4,
                                //           ),
                                //         ),
                                //         child: isCertified
                                //             ? Icon(
                                //                 Icons.check,
                                //                 size: 16,
                                //                 color: theme.context.of(context).dividerColor,
                                //               )
                                //             : null,
                                //       ),
                                //     ),
                                //     SizedBox(width: 12),
                                //     Text(
                                //       "I certify that I am 18 years old",
                                //       style: TextStyle(
                                //         color: theme.context.of(context).textTheme.bodyMedium?.color,
                                //         fontSize: 14,
                                //       ),
                                //     ),
                                //   ],
                                // ),
                                SizedBox(height: 13),
                                _buildSubmitButton(context, isLoading),
                                SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.6),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: theme.context.of(context).primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildReferralField(BuildContext context) {
  return TextField(
    controller: referralController,
    keyboardType: TextInputType.text,
    style: TextStyle(
      color: theme.context.of(context).textTheme.bodyLarge?.color,
      fontSize: 16,
    ),
    decoration: InputDecoration(
      labelText: "Referral Code (Optional)",
      labelStyle: TextStyle(
        color: theme.context.of(context).textTheme.labelLarge?.color,
      ),
      prefixIcon: Icon(
        Icons.card_giftcard,
        color: theme.context.of(context).primaryColor,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: theme.context.of(context).focusColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: theme.context.of(context).primaryColor,
          width: 1.5,
        ),
      ),
    ),
  );
}

  Widget _buildOtpField(BuildContext context) {
    return SizedBox(
      child: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: theme.context.of(context).primaryColor,
          ),
        ),
        child: TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          maxLength: 6,
          style: TextStyle(
            color: theme.context.of(context).textTheme.bodyLarge?.color,
            fontSize: 16,
            height: 1.43,
          ),
          decoration: InputDecoration(
            counterText: "",
            labelText: "Enter Your OTP",
            labelStyle: TextStyle(
              color: theme.context.of(context).textTheme.labelLarge?.color,
              height: 1.43,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.context.of(context).focusColor,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.context.of(context).colorScheme.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, bool isLoading) {
    return GestureDetector(
      onTap: isLoading ? null : () => _onVerifyPressed(context),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.context.of(context).primaryColor,
              theme.context.of(context).primaryColor.withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(9.58),
        ),
        alignment: Alignment.center,
        child: Text(
          "Submit",
          style: GoogleFonts.roboto(
            color: Colors.white,
            fontSize: 16.77,
            fontWeight: FontWeight.w600,
            height: 1.43,
          ),
        ),
      ),
    );
  }
}

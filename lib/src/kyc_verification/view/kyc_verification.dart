import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/kyc_verification/bloc/kyc_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gb_lottery/src/app/app_theme.dart';

class KycVerification extends StatefulWidget {
  const KycVerification({super.key});

  @override
  State<KycVerification> createState() => _KycVerificationState();
}

class _KycVerificationState extends State<KycVerification> {
  final String uploadIcon = "assets/images/kyc/upload_icon.webp";

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<KycBloc>()..add(const LoadKycStatus()),
      child: BlocListener<KycBloc, KycState>(
        listener: (context, state) {
          if (state.status == KycStatus.loaded &&
              state.kycDetails?.status == 'Submitted') {
            context.pushNamed(RouteName.kycFileUpdateSuccess);
          } else if (state.status == KycStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: theme.context.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: BlocBuilder<KycBloc, KycState>(
          builder: (context, state) {
            final isLoading = state.status == KycStatus.loading;
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) return;
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
              child: Scaffold(
                backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
                appBar: const DefaultTopNavigationBar(
                  title: 'KYC Verification',
                  actions: [],
                ),
                body: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: theme.context.of(context).scaffoldBackgroundColor,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 80),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                'Verify your Documents to join Cash Contests',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  height: 1.43,
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              child: Text(
                                'This helps us to ensure youâ€™re\nfrom a restricted state',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  color: theme.context.of(context).textTheme.bodySmall?.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  height: 1.43,
                                ),
                              ),
                            ),
                            SizedBox(height: 60),
                            Container(
                              width: 300,
                              height: 240,
                              decoration: BoxDecoration(
                                color: theme.context.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Opacity(
                                    opacity: 0.4,
                                    child: Image.asset(
                                      uploadIcon,
                                      width: 100,
                                      height: 100,
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Click to upload your documents',
                                    style: GoogleFonts.inter(
                                      color: theme.context.of(context).textTheme.bodyLarge?.color,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 50),
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerRight,
                                    end: Alignment.centerLeft,
                                    colors: [
                                      theme.context.of(context).primaryColor,
                                      theme.context.of(context).primaryColor.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          context.read<KycBloc>().add(
                                            const SubmitKyc("dummy_path"),
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'Submit',
                                    style: GoogleFonts.roboto(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    if (isLoading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: theme.context.of(context).primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

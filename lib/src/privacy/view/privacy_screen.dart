import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/privacy/bloc/privacy_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<PrivacyBloc>()..add(const FetchPrivacyPolicy()),
      child: Scaffold(
        backgroundColor: theme.context.of(context).scaffoldBackgroundColor,

        appBar: AppBar(
          backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: theme.context.of(context).appBarTheme.iconTheme?.color,
            ),
            onPressed: () {
              context.go('/home');
            },
          ),
          title: Text(
            "Privacy",
            style: theme.context
                .of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),

        body: BlocBuilder<PrivacyBloc, PrivacyState>(
          builder: (context, state) {
            if (state.status == PrivacyStatus.loading) {
              return Center(
                child: CircularProgressIndicator(
                  color: theme.context.of(context).primaryColor,
                ),
              );
            }

            final privacy = state.privacy;

            final contentText = privacy?.content ?? '';

            final lastUpdated = privacy?.lastUpdated ?? '03/16/2026';

            return RefreshIndicator(
              onRefresh: () async {
                context.read<PrivacyBloc>().add(const FetchPrivacyPolicy());

                await Future.delayed(const Duration(seconds: 1));
              },

              color: const Color(0xFFDFC45C),

              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        "Privacy Policy",
                        style: GoogleFonts.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 20),

                      sectionTitle("Introduction"),

                      sectionContent(
                        contentText.isNotEmpty
                            ? contentText
                            : "Welcome to GP Lottery B2C.\n\n"
                                  "We respect your privacy and are committed to protecting your personal information. "
                                  "This Privacy Notice explains how we collect, use, and safeguard your data when you visit "
                                  "our website or use our services.",
                      ),

                      sectionTitle("Data We Collect About You"),

                      sectionContent(
                        "You can browse the GP Lottery B2C website without providing personal information. "
                        "However, to access certain services or features, we may collect and process the following types of data:",
                      ),

                      const SizedBox(height: 12),

                      bulletPoint(
                        "Identity Data: Name, username, and date of birth.",
                      ),

                      bulletPoint(
                        "Contact Data: Email address, phone number, and billing address.",
                      ),

                      bulletPoint(
                        "Verification Data: Government-issued ID, proof of address, or payment verification documents.",
                      ),

                      bulletPoint(
                        "Financial Data: Bank account and payment card information.",
                      ),

                      bulletPoint(
                        "Transaction Data: Payment details, invoices, purchase history, and billing records.",
                      ),

                      bulletPoint(
                        "Technical Data: IP address, browser type, device information, and website activity data.",
                      ),

                      sectionTitle("How We Use Your Personal Data"),

                      sectionContent(
                        "GP Lottery B2C uses your personal data to operate, manage, and improve our services efficiently and securely.",
                      ),

                      const SizedBox(height: 12),

                      bulletPoint("Creating and managing user accounts"),

                      bulletPoint("Processing transactions and payments"),

                      bulletPoint(
                        "Verifying user identity and preventing fraud",
                      ),

                      bulletPoint(
                        "Providing customer support and responding to inquiries",
                      ),

                      bulletPoint(
                        "Improving website functionality and business operations",
                      ),

                      bulletPoint(
                        "Complying with legal and regulatory obligations",
                      ),

                      sectionTitle("Data Security Measures"),

                      sectionContent(
                        "Protecting your personal data is a top priority for GP Lottery B2C. "
                        "We implement industry-standard technical, administrative, and organizational security measures designed to safeguard your information.",
                      ),

                      const SizedBox(height: 12),

                      bulletPoint("Secure Socket Layer (SSL) encryption"),

                      bulletPoint("Firewall and network security protections"),

                      bulletPoint("Restricted access to personal information"),

                      bulletPoint("Secure payment processing systems"),

                      bulletPoint(
                        "Routine monitoring and vulnerability assessments",
                      ),

                      sectionTitle("Your Legal Rights"),

                      sectionContent(
                        "Depending on your location and applicable privacy regulations, you may have certain rights regarding your personal data.",
                      ),

                      const SizedBox(height: 12),

                      bulletPoint(
                        "The right to access your personal information",
                      ),

                      bulletPoint(
                        "The right to request correction of inaccurate data",
                      ),

                      bulletPoint(
                        "The right to request deletion of personal information",
                      ),

                      bulletPoint(
                        "The right to withdraw consent for marketing communications",
                      ),
                      bulletPoint(
                        "The right to data portability",
                      ),
                      sectionTitle("Glossary of Terms"),

                      bulletPoint(
                        "Personal Data refers to any information that identifies or can identify an individual.",
                      ),
                      bulletPoint(
                        "Processing means collecting, storing, using, sharing, or handling personal data in any way.",
                      ),
                      bulletPoint(
                        "Cookies are small text files stored on your device to improve website functionality and user experience.",
                      ),
                      bulletPoint(
                        "Third parties refer to external companies or service providers who assist in operating our services.",
                      ),
                      bulletPoint(
                        "User refers to any individual or business accessing or using GP Lottery B2B services.",
                      ),
                      bulletPoint(
                        "Applicable Laws refer to privacy and data protection regulations governing the collection and use of personal data.",
                      ),

                      sectionTitle("Security and Data Protection"),

                      sectionContent(
                        "GP Lottery B2B is committed to maintaining a secure and trustworthy platform environment. "
                        "We regularly review and update our security systems, internal processes, and compliance procedures.\n\n"
                        "Access to personal information is limited to authorized personnel who require the information to perform legitimate business functions.",
                      ),

                      sectionTitle("Anti-Spam Policy"),

                      sectionContent(
                        "GP Lottery B2B maintains a strict anti-spam policy and is committed to responsible communication practices. "
                        "We do not send unsolicited marketing emails, messages, or promotional content without appropriate consent.\n\n"
                        "Every marketing communication includes an option to unsubscribe or manage communication preferences.\n\n"
                        "We prohibit the use of our platform for spam-related activities, fraudulent messaging, or unauthorized bulk communications.",
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget sectionContent(String text) {
    return Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 12,
        height: 1.7,
        color: Colors.white70,
      ),
    );
  }

  Widget bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6, color: Color(0xFFDFC45C)),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                height: 1.6,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

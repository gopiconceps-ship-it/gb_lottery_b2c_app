import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/terms_conditions/bloc/terms_conditions_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<TermsConditionsBloc>()
            ..add(const FetchTermsAndConditions()),
      child: Scaffold(
        backgroundColor:
            theme.context.of(context).scaffoldBackgroundColor,

        appBar: AppBar(
          backgroundColor:
              theme.context.of(context).scaffoldBackgroundColor,
          elevation: 0,

          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: theme
                  .context
                  .of(context)
                  .appBarTheme
                  .iconTheme
                  ?.color,
            ),
            onPressed: () {
              context.go('/home');
            },
          ),

          title: Text(
            "Terms & Conditions",
            style: theme.context
                .of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
                  color: theme
                      .context
                      .of(context)
                      .textTheme
                      .bodyLarge
                      ?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),

        body:
            BlocBuilder<
              TermsConditionsBloc,
              TermsConditionsState
            >(
              builder: (context, state) {
                if (state.status ==
                    TermsConditionsStatus.loading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: const Color(0xFFDFC45C),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<TermsConditionsBloc>()
                        .add(
                          const FetchTermsAndConditions(),
                        );

                    await Future.delayed(
                      const Duration(seconds: 1),
                    );
                  },

                  color: const Color(0xFFDFC45C),

                  child: SingleChildScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            "Terms & Conditions",
                            style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 20),

                          sectionTitle(
                            "1. Acceptance of Terms",
                          ),

                          sectionContent(
                            "Welcome to GB Lottery B2C. "
                            "These Terms and Conditions (“Terms”) govern your access to and use of our website, platform, products, applications, and services operated by GB Lottery B2C.\n\n"
                            "By accessing, browsing, registering, or using any part of our platform, you acknowledge that you have read, understood, and agreed to comply with these Terms and Conditions, our Privacy Policy, and any additional policies or guidelines that may apply to specific services.\n\n"
                            "If you do not agree with these Terms, you must discontinue use of the platform immediately.",
                          ),

                          sectionTitle(
                            "2. Eligibility and Legal Requirements",
                          ),

                          sectionContent(
                            "By using GB Lottery B2C, you confirm and warrant that:",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "You are at least 18 years old or meet the legal age requirement applicable in your jurisdiction.",
                          ),

                          bulletPoint(
                            "You have the legal authority and capacity to enter into a binding agreement.",
                          ),

                          bulletPoint(
                            "Your use of the platform complies with all local, national, and international laws and regulations.",
                          ),

                          bulletPoint(
                            "You are not prohibited by any applicable law from accessing or using our services.",
                          ),

                          sectionTitle(
                            "3. User Registration and Account Responsibilities",
                          ),

                          sectionContent(
                            "Certain features or services may require account registration. "
                            "When creating an account, users agree to provide accurate, complete, and current information.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Maintaining the confidentiality of login credentials",
                          ),

                          bulletPoint(
                            "Securing access to their devices and accounts",
                          ),

                          bulletPoint(
                            "Updating account information when necessary",
                          ),

                          bulletPoint(
                            "Monitoring all activities conducted through their account",
                          ),

                          sectionTitle(
                            "4. Permitted Use of the Platform",
                          ),

                          sectionContent(
                            "Users may access and use GB Lottery B2C solely for lawful and authorized purposes. Users agree not to:",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Violate any applicable laws, regulations, or third-party rights",
                          ),

                          bulletPoint(
                            "Engage in fraudulent, deceptive, or misleading conduct",
                          ),

                          bulletPoint(
                            "Attempt to gain unauthorized access to systems, servers, or databases",
                          ),

                          bulletPoint(
                            "Distribute malware, harmful code, or malicious software",
                          ),

                          bulletPoint(
                            "Use bots, automated tools, or scripts to access or scrape platform content",
                          ),

                          bulletPoint(
                            "Interfere with website performance, infrastructure, or security",
                          ),

                          bulletPoint(
                            "Upload false, offensive, defamatory, or illegal content",
                          ),

                          bulletPoint(
                            "Use the platform for money laundering, unauthorized transactions, or criminal activity",
                          ),

                          sectionTitle(
                            "5. Services and Transactions",
                          ),

                          sectionContent(
                            "GB Lottery B2C provides digital entertainment and transaction-related services through its platform.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Transactions must be lawful, authorized, and legitimate",
                          ),

                          bulletPoint(
                            "Submitted payment information must be accurate and valid",
                          ),

                          bulletPoint(
                            "Users are responsible for ensuring sufficient funds and authorized payment methods",
                          ),

                          bulletPoint(
                            "Any transaction disputes must be reported promptly",
                          ),

                          sectionTitle(
                            "6. Payment Processing and Billing",
                          ),

                          sectionContent(
                            "Payments made through GB Lottery B2C may be processed using third-party payment gateways, financial institutions, or payment processors.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Payment providers operate independently from GB Lottery B2C",
                          ),

                          bulletPoint(
                            "Payment processing times may vary depending on financial institutions",
                          ),

                          bulletPoint(
                            "Additional charges, taxes, exchange rates, or processing fees may apply",
                          ),

                          bulletPoint(
                            "Failed or declined transactions may occur due to external systems beyond our control",
                          ),

                          sectionTitle(
                            "7. Identity Verification and Compliance Procedures",
                          ),

                          sectionContent(
                            "To comply with applicable laws, anti-fraud regulations, and internal security policies, GB Lottery B2C may require users to complete identity verification procedures.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Government-issued identification documents",
                          ),

                          bulletPoint(
                            "Proof of address",
                          ),

                          bulletPoint(
                            "Payment method verification",
                          ),

                          bulletPoint(
                            "Additional compliance checks",
                          ),

                          sectionTitle(
                            "8. Intellectual Property Rights",
                          ),

                          sectionContent(
                            "All content, technology, software, branding, logos, trademarks, graphics, designs, text, databases, and platform materials available on GB Lottery B2C are protected under intellectual property laws.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Reproduce, modify, distribute, or republish platform content",
                          ),

                          bulletPoint(
                            "Reverse engineer or copy platform software or technology",
                          ),

                          bulletPoint(
                            "Use trademarks or branding without written permission",
                          ),

                          bulletPoint(
                            "Commercially exploit platform content for unauthorized purposes",
                          ),

                          sectionTitle(
                            "9. Privacy and Data Protection",
                          ),

                          sectionContent(
                            "GB Lottery B2C is committed to protecting user privacy and personal data. "
                            "Our collection, storage, processing, and use of information are governed by our Privacy Policy.",
                          ),

                          sectionTitle(
                            "10. Third-Party Services and External Links",
                          ),

                          sectionContent(
                            "The platform may contain links, integrations, or references to third-party websites, services, software, or content.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Accuracy of third-party content",
                          ),

                          bulletPoint(
                            "External privacy or security practices",
                          ),

                          bulletPoint(
                            "Service interruptions or failures",
                          ),

                          bulletPoint(
                            "Third-party transactions or disputes",
                          ),

                          sectionTitle(
                            "11. Security and Platform Availability",
                          ),

                          sectionContent(
                            "GB Lottery B2C implements commercially reasonable security measures to protect systems, transactions, and user data.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Services will always be available without interruption",
                          ),

                          bulletPoint(
                            "The platform will be free from errors or technical issues",
                          ),

                          bulletPoint(
                            "Systems will remain immune to cyber threats or unauthorized attacks",
                          ),

                          bulletPoint(
                            "Data transmission over the Internet will be fully secure",
                          ),

                          sectionTitle(
                            "12. Limitation of Liability",
                          ),

                          sectionContent(
                            "To the maximum extent permitted by law, GB Lottery B2C and its affiliates shall not be liable for indirect, incidental, special, or consequential damages.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Financial losses or lost opportunities",
                          ),

                          bulletPoint(
                            "Service interruptions or platform downtime",
                          ),

                          bulletPoint(
                            "Data loss, corruption, or unauthorized access",
                          ),

                          bulletPoint(
                            "Delayed or failed transactions",
                          ),

                          bulletPoint(
                            "Third-party actions, software, or services",
                          ),

                          sectionTitle(
                            "13. Disclaimer of Warranties",
                          ),

                          sectionContent(
                            "GB Lottery B2C provides services on an “as is,” “as available,” and “with all faults” basis without warranties of any kind.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint("Merchantability"),

                          bulletPoint(
                            "Fitness for a particular purpose",
                          ),

                          bulletPoint("Non-infringement"),

                          bulletPoint(
                            "Accuracy and reliability",
                          ),

                          bulletPoint(
                            "Continuous service availability",
                          ),

                          sectionTitle(
                            "14. Suspension, Restriction, and Termination",
                          ),

                          sectionContent(
                            "GB Lottery B2C reserves the right to suspend, restrict, disable, or permanently terminate user accounts without prior notice.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint(
                            "Violated these Terms and Conditions",
                          ),

                          bulletPoint(
                            "Engaged in fraudulent or suspicious activity",
                          ),

                          bulletPoint(
                            "Provided false or misleading information",
                          ),

                          bulletPoint(
                            "Breached security protocols",
                          ),

                          bulletPoint(
                            "Misused the platform or services",
                          ),

                          bulletPoint(
                            "Violated applicable laws or regulations",
                          ),

                          sectionTitle("15. Indemnification"),

                          sectionContent(
                            "Users agree to defend, indemnify, and hold harmless GB Lottery B2C and its affiliates from and against all claims and liabilities arising from misuse of the platform.",
                          ),

                          sectionTitle(
                            "16. Changes and Updates to Terms",
                          ),

                          sectionContent(
                            "GB Lottery B2C reserves the right to update, modify, or replace these Terms and Conditions at any time without prior notice.",
                          ),

                          sectionTitle(
                            "17. Governing Law and Jurisdiction",
                          ),

                          sectionContent(
                            "These Terms and Conditions shall be governed and interpreted in accordance with the laws applicable in the jurisdiction where GB Lottery B2C operates.",
                          ),

                          sectionTitle("18. Force Majeure"),

                          sectionContent(
                            "GB Lottery B2C shall not be held responsible for delays, failures, or interruptions caused by events beyond our reasonable control.",
                          ),

                          const SizedBox(height: 12),

                          bulletPoint("Natural disasters"),

                          bulletPoint("Government actions"),

                          bulletPoint(
                            "Internet or telecommunications failures",
                          ),

                          bulletPoint("Cyberattacks"),

                          bulletPoint("Power outages"),

                          bulletPoint("Labor disputes"),

                          bulletPoint(
                            "Financial system disruptions",
                          ),

                          bulletPoint(
                            "Pandemics or public emergencies",
                          ),

                          sectionTitle("19. Severability"),

                          sectionContent(
                            "If any provision of these Terms and Conditions is determined to be unlawful, invalid, or unenforceable, the remaining provisions shall remain fully valid and enforceable.",
                          ),

                          sectionTitle("20. Contact Information"),

                          sectionContent(
                            "For questions, concerns, legal notices, or support requests regarding these Terms and Conditions, users may contact GB Lottery B2C through our official communication channels.",
                          ),

                          const SizedBox(height: 20),

                          Text(
                            "By continuing to use GB Lottery B2C, you acknowledge that you have read, understood, and agreed to these Terms and Conditions.",
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              height: 1.7,
                              fontWeight:
                                  FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 60),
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
      padding: const EdgeInsets.only(bottom: 10, top: 20),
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
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(
              Icons.circle,
              size: 6,
              color: Color(0xFFDFC45C),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dmSans(
                fontSize: 14,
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
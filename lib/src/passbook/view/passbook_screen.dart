import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/passbook/bloc/transaction_bloc.dart';
import 'package:gb_lottery/src/passbook/repo/transaction_repository.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'widgets/passbook_details_card.dart';
import 'widgets/transaction_details_card.dart';

class PassbookScreen extends StatefulWidget {
  const PassbookScreen({super.key});

  @override
  State<PassbookScreen> createState() => _PassbookScreenState();
}

class _PassbookScreenState extends State<PassbookScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const platform = MethodChannel('secure_screen');

  @override
  void initState() {
    super.initState();
    enableSecure();
    _tabController = TabController(length: 2, vsync: this);
  }

   Future<void> enableSecure() async {
    try {
      await platform.invokeMethod('enableSecure');
    } catch (e) {
      debugPrint("Enable secure failed: $e");
    }
  }

  Future<void> disableSecure() async {
    try {
      await platform.invokeMethod('disableSecure');
    } catch (e) {
      debugPrint("Disable secure failed: $e");
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    disableSecure();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        appBar: AppBar(
          backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        title: Text(
          "Passbook",
          style: theme.context.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 2,
          indicatorSize: TabBarIndicatorSize.tab,
          // Label styles to match your design
          labelColor: Colors.white,
          labelStyle: TextStyle(
            fontSize: 16,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.16,
          ),
          unselectedLabelColor: Colors.white.withValues(alpha: 0.50),
          unselectedLabelStyle: TextStyle(
            fontSize: 16,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.16,
          ),
          tabs: const [
            Tab(height: 40, text: "Passbook"),
            Tab(height: 40, text: "Transactions"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPassbookList(), _buildTransactionList()],
      ),
    ),
  );
}

String formatDate(DateTime date) {
  return DateFormat('dd MMM yyyy, hh:mm a').format(date);
}

  Widget _buildPassbookList() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        _dateHeader("Sun Aug 14 2022"),
        const PassbookDetailsCard(
          title: "Rummy Winnings",
          subtitle: "Credited to Wallet",
          amount: "+ ₹10",
          isCredit: true,
          transactionId: "TXN_9394848-329393",
          contestId: "contest_001",
          dateTime: "22-05-2022 14:24 PM",
        ),
        const PassbookDetailsCard(
          title: "Entry Fee",
          subtitle: "Debited from Wallet",
          amount: "- ₹20",
          isCredit: false,
          transactionId: "TXN_112233-4455",
          contestId: "contest_005",
          dateTime: "22-05-2022 16:10 PM",
        ),
      ],
    );
  }


Widget _buildTransactionList() {
  return BlocProvider(
    create: (_) => getIt<TransactionBloc>()..add(FetchTransactions()),
    child: BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        switch (state.status) {
          case TransactionStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case TransactionStatus.failure:
            return Center(child: Text(state.message));

          case TransactionStatus.success:
            final transactions = state.transactions;

            if (transactions.isEmpty) {
              return const Center(child: Text("No transactions found"));
            }

            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];

                return TransactionDetailsCard(
                  title: tx.category,
                  subtitle: tx.description,
                  amount:
                      "${tx.type == "CREDIT" ? "+" : "-"} ₹${tx.amount}",
                  isCredit: tx.type == "CREDIT",
                  transactionId: tx.id,
                  account: "-",
                  utr: "-",
                  dateTime: tx.createdAt.toString(),
                  note: tx.description,
                );
              },
            );

          case TransactionStatus.initial:
          default:
            return const SizedBox();
        }
      },
    ),
  );
}
  //
  // Widget _buildTransactionList() {
  //   return ListView(
  //     physics: const BouncingScrollPhysics(),
  //     children: [
  //       _dateHeader("Sun Aug 14 2022"),
  //       const TransactionDetailsCard(
  //         title: "UPI",
  //         subtitle: "Debited from Wallet",
  //         amount: "- ₹1500",
  //         isCredit: false,
  //         transactionId: "39394848-329393",
  //         account: "pravensigh@okhdfcbank",
  //         utr: "39394848329393",
  //         dateTime: "22-05-2022 14:24 PM",
  //         note: "Amount has been successfully credited to upi account.",
  //       ),
  //     ],
  //   );
  // }

  Widget _dateHeader(String date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        date,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.60),
          fontSize: 14,
          fontFamily: GoogleFonts.inter().fontFamily,
        ),
      ),
    );
  }
}






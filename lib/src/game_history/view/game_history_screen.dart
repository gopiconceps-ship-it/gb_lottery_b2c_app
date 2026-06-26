import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/game_history_model.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/game_history/bloc/game_history_bloc.dart';
import 'package:gb_lottery/src/game_history/view/widgets/export_file.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'widgets/history_filter_bar.dart';
import 'widgets/history_card.dart';

class GameHistoryScreen extends StatefulWidget {
  const GameHistoryScreen({super.key});

  @override
  State<GameHistoryScreen> createState() => _GameHistoryScreenState();
}

class _GameHistoryScreenState extends State<GameHistoryScreen> {
  String selectedCategory = "All";
  String selectedDateFilter = "Today";
  String selectedExportType = "";

  String _getGameType(Order order) {
    for (var item in order.orderItems) {
      final name = item.gameName.toLowerCase();

      if (name.contains("digit")) return "Lottery";
      if (name.contains("casino")) return "Casino";
      if (name.contains("sport")) return "Sports";
      if (name.contains("horse")) return "Horse Riding";
    }
    return "Lottery";
  }

 List<Order> _filterOrders(List<Order> orders) {
  final now = DateTime.now();

  DateTime startDate;
  DateTime endDate = now;

  switch (selectedDateFilter) {
    case "Today":
      startDate = DateTime(now.year, now.month, now.day);
      break;

    case "This Week":
      startDate = now.subtract(Duration(days: now.weekday - 1));
      startDate = DateTime(startDate.year, startDate.month, startDate.day);
      break;

    case "This Month":
      startDate = DateTime(now.year, now.month, 1);
      break;

    case "This Year":
      startDate = DateTime(now.year, 1, 1);
      break;

    default:
      startDate = DateTime(2000); // fallback = all data
  }

  final dateFiltered = orders.where((order) {
    try {
      final orderDate = DateTime.parse(order.timestamp);
      return orderDate.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
             orderDate.isBefore(endDate.add(const Duration(seconds: 1)));
    } catch (_) {
      return false;
    }
  }).toList();

  // then apply category filter
  if (selectedCategory == "All") return dateFiltered;

  return dateFiltered.where((order) {
    final type = _getGameType(order);
    return type == selectedCategory;
  }).toList();
}

  Color _getStatusColor(String status) {
    switch (status) {
      case "CONFIRMED":
        return Colors.green;
      case "LOCKED":
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  String _formatDate(Order order) {
    try {
      final date = DateTime.parse(order.timestamp);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (_) {
      return "-";
    }
  }

  Widget _buildActionButton(String label, IconData? icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.context.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 4),
            Icon(icon, color: Colors.white, size: 18),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderBloc>()..add(FetchOrders()),
      child: Scaffold(
        backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
        appBar: DefaultTopNavigationBar(
          title: 'Game History',
          showwallet: true,
          onBackTap: () => context.pop(),
          actions: [],
        ),
        body: Column(
          children: [
            /// FILTER
            HistoryFilterBar(
              selectedCategory: selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  selectedCategory = category;
                });
              },
            ),

            /// BUTTONS
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  /// DATE FILTER DROPDOWN
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      setState(() {
                        selectedDateFilter = value;
                      });
                      debugPrint("Selected Filter: $value");
                    },
                    color: theme.context.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: "Today", child: Text("Today")),
                      const PopupMenuItem(
                        value: "This Week",
                        child: Text("This Week"),
                      ),
                      const PopupMenuItem(
                        value: "This Month",
                        child: Text("This Month"),
                      ),
                      const PopupMenuItem(
                        value: "This Year",
                        child: Text("This Year"),
                      ),
                    ],
                    child: _buildActionButton(
                      selectedDateFilter,
                      Icons.keyboard_arrow_down,
                    ),
                  ),

                  const SizedBox(width: 8),

                  /// EXPORT DROPDOWN
                  BlocBuilder<OrderBloc, OrderState>(
                    builder: (context, state) {
                      return PopupMenuButton<String>(
                        onSelected: (value) async {
                          setState(() {
                            selectedExportType = value;
                          });

                          if (value == "PDF") {
                            if (state.status == OrderStatus.success) {
                              final filteredOrders = _filterOrders(
                                state.orders,
                              );

                              await exportOrdersToPdf(context, filteredOrders);
                            }
                          }

                          if (value == "Excel") {
                            if (state.status == OrderStatus.success) {
                              final filteredOrders = _filterOrders(
                                state.orders,
                              );

                              await exportOrdersToExcel(
                                context,
                                filteredOrders,
                              );
                            }
                          }
                        },
                        color: theme.context.of(context).cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: "PDF",
                            child: Text("PDF File"),
                          ),
                          const PopupMenuItem(
                            value: "Excel",
                            child: Text("Excel File"),
                          ),
                        ],
                        child: _buildActionButton(
                          "Export",
                          Icons.keyboard_arrow_down,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            /// LIST
            Expanded(
              child: BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  if (state.status == OrderStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == OrderStatus.failure) {
                    return Center(child: Text(state.message));
                  }

                  if (state.status == OrderStatus.success) {
                    final filteredOrders = _filterOrders(state.orders);

                    if (filteredOrders.isEmpty) {
                      return const Center(child: Text("No Data Found"));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];

                        final List<Map<String, dynamic>> ticketList = [];

                        for (var item in order.orderItems) {
                          for (var ticket in item.tickets) {
                            final totalPrice = item.price * ticket.quantity;

                            ticketList.add({
                              "gameName": item.gameName,
                              "digits": item.digits,
                              "ticket": ticket,
                              "price": totalPrice,
                              "quantity": ticket.quantity,
                              "unitPrice": item.price,
                            });
                          }
                        }

                        return Column(
                          children: ticketList.map((data) {
                            final ticket = data["ticket"] as Ticket;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: HistoryCard(
                                type: HistoryType.lottery,
                                title: "Lottery",
                                statusLabel: order.status,
                                statusColor: _getStatusColor(order.status),
                                winningAmount: "₹0",
                                details: [
                                  HistoryDetailRow(
                                    label: "State",
                                    value: order.stateName,
                                  ),
                                  HistoryDetailRow(
                                    label: "Game",
                                    value: order.drawName,
                                  ),
                                  HistoryDetailRow(
                                    label: "Series",
                                    value: "${data["digits"]} Digit",
                                  ),
                                  const Divider(
                                    color: Colors.white12,
                                    height: 24,
                                  ),
                                  HistoryDetailRow(
                                    label: "Ticket No",
                                    value: ticket.label,
                                  ),
                                  HistoryDetailRow(
                                    label: "Ticket Price",
                                    value: "₹${data["price"]}",
                                  ),
                                  HistoryDetailRow(
                                    label: "Draw Date",
                                    value: _formatDate(order),
                                  ),
                                  HistoryDetailRow(
                                    label: "Draw Time",
                                    value: order.drawTime.isNotEmpty
                                        ? order.drawTime
                                        : "-",
                                  ),
                                  const Divider(
                                    color: Colors.white12,
                                    height: 24,
                                  ),
                                  HistoryDetailRow(
                                    label: "Qty",
                                    value: "${data["quantity"]}",
                                  ),
                                  HistoryDetailRow(
                                    label: "Total Amount",
                                    value: "₹${data["price"]}",
                                  ),
                                  HistoryDetailRow(
                                    label: "Winning Amount",
                                    value: "",
                                  ),
                                  HistoryDetailRow(
                                    label: "Result",
                                    value: order.status,
                                    valueColor: _getStatusColor(order.status),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:gb_lottery/src/common/models/game_history_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:excel/excel.dart';
import 'package:open_filex/open_filex.dart';

Future<void> exportOrdersToPdf(
  BuildContext context,
  List<Order> orders,
) async {
  try {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            pw.Text(
              "Game History Report",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 10),

            pw.Text(
              "Generated on: ${DateFormat('dd MMM yyyy hh:mm a').format(DateTime.now())}",
              style: const pw.TextStyle(fontSize: 12),
            ),

            pw.SizedBox(height: 20),

            ...orders.map((order) {
              final List<pw.Widget> ticketWidgets = [];

              for (var item in order.orderItems) {
                for (var ticket in item.tickets) {
                  final totalPrice = item.price * ticket.quantity;

                  ticketWidgets.add(
                    pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 16),
                      padding: const pw.EdgeInsets.all(14),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(
                          color: PdfColors.grey400,
                        ),
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Column(
                        crossAxisAlignment:
                            pw.CrossAxisAlignment.start,
                        children: [
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                order.drawName,
                                style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: pw.BoxDecoration(
                                  color: order.status == "CONFIRMED"
                                      ? PdfColors.green
                                      : order.status == "LOCKED"
                                          ? PdfColors.orange
                                          : PdfColors.red,
                                  borderRadius:
                                      pw.BorderRadius.circular(10),
                                ),
                                child: pw.Text(
                                  order.status,
                                  style: pw.TextStyle(
                                    color: PdfColors.white,
                                    fontSize: 10,
                                    fontWeight:
                                        pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          pw.SizedBox(height: 12),

                          _pdfRow(
                            "State",
                            order.stateName,
                          ),

                          _pdfRow(
                            "Game",
                            item.gameName,
                          ),

                          _pdfRow(
                            "Series",
                            "${item.digits} Digit",
                          ),

                          _pdfRow(
                            "Ticket No",
                            ticket.label,
                          ),

                          _pdfRow(
                            "Qty",
                            "${ticket.quantity}",
                          ),

                          _pdfRow(
                            "Unit Price",
                            "₹${item.price}",
                          ),

                          _pdfRow(
                            "Total Amount",
                            "₹$totalPrice",
                          ),

                          _pdfRow(
                            "Draw Time",
                            order.drawTime.isNotEmpty
                                ? order.drawTime
                                : "-",
                          ),

                          _pdfRow(
                            "Date",
                            DateFormat('yyyy-MM-dd').format(
                              DateTime.parse(order.timestamp),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }

              return pw.Column(children: ticketWidgets);
            }).toList(),
          ];
        },
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final file = File(
      "${directory.path}/game_history_${DateTime.now().millisecondsSinceEpoch}.pdf",
    );

    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("PDF Exported Successfully"),
      ),
    );

    await OpenFilex.open(file.path);
  } catch (e) {
    debugPrint("PDF ERROR: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Failed to export PDF: $e"),
      ),
    );
  }
}

pw.Widget _pdfRow(String title, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 110,
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}



Future<void> exportOrdersToExcel(
  BuildContext context,
  List<Order> orders,
) async {
  try {
    final excel = Excel.createExcel();

    final Sheet sheet = excel['Game History'];

    /// HEADER STYLE
    final CellStyle headerStyle = CellStyle(
      bold: true,
      fontSize: 12,
      horizontalAlign: HorizontalAlign.Center,
    );

    /// HEADERS
    final headers = [
      "State",
      "Game",
      "Series",
      "Ticket No",
      "Qty",
      "Unit Price",
      "Total Amount",
      "Status",
      "Draw Time",
      "Date",
    ];

    /// ADD HEADER ROW
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(
          columnIndex: i,
          rowIndex: 0,
        ),
      );

      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    int rowIndex = 1;

    /// DATA
    for (var order in orders) {
      for (var item in order.orderItems) {
        for (var ticket in item.tickets) {
          final totalPrice =
              item.price * ticket.quantity;

          final rowData = [
            order.stateName,
            item.gameName,
            "${item.digits} Digit",
            ticket.label,
            ticket.quantity.toString(),
            "₹${item.price}",
            "₹$totalPrice",
            order.status,
            order.drawTime.isNotEmpty
                ? order.drawTime
                : "-",
            DateFormat('yyyy-MM-dd').format(
              DateTime.parse(order.timestamp),
            ),
          ];

          for (int col = 0;
              col < rowData.length;
              col++) {
            sheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: col,
                    rowIndex: rowIndex,
                  ),
                )
                .value = TextCellValue(
              rowData[col],
            );
          }

          rowIndex++;
        }
      }
    }

    /// COLUMN WIDTHS
    sheet.setColumnWidth(0, 18);
    sheet.setColumnWidth(1, 22);
    sheet.setColumnWidth(2, 16);
    sheet.setColumnWidth(3, 22);
    sheet.setColumnWidth(4, 10);
    sheet.setColumnWidth(5, 16);
    sheet.setColumnWidth(6, 18);
    sheet.setColumnWidth(7, 14);
    sheet.setColumnWidth(8, 18);
    sheet.setColumnWidth(9, 18);

    /// SAVE FILE
    final directory =
        await getApplicationDocumentsDirectory();

    final filePath =
        "${directory.path}/game_history_${DateTime.now().millisecondsSinceEpoch}.xlsx";

    final fileBytes = excel.encode();

    final file = File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(fileBytes!);

    /// SUCCESS
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Excel Exported Successfully",
        ),
      ),
    );

    /// OPEN FILE
    await OpenFilex.open(file.path);
  } catch (e) {
    debugPrint("EXCEL ERROR: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Failed to export Excel: $e",
        ),
      ),
    );
  }
}
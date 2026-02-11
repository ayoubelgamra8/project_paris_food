import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/theme.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final supabase = Supabase.instance.client;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 40),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildStatsGrid()),
                const SizedBox(width: 30),
                Expanded(flex: 1, child: _buildActionsPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'REPORTS & ARCHIVE',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        Text(
          'Manage your monthly data and export financial reports',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: supabase.from('orders').select(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final orders = snapshot.data!;
        final totalSales = orders.fold(
          0.0,
          (sum, item) => sum + (item['order_total'] ?? 0),
        );
        final orderCount = orders.length;

        // Calculate current month sales
        final now = DateTime.now();
        final startOfMonth = DateTime(now.year, now.month, 1);
        final monthOrders = orders
            .where((o) => DateTime.parse(o['created_at']).isAfter(startOfMonth))
            .toList();
        final monthSales = monthOrders.fold(
          0.0,
          (sum, item) => sum + (item['order_total'] ?? 0),
        );

        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              'TOTAL SALES',
              '${totalSales.toInt()} DH',
              Icons.account_balance_wallet_outlined,
              Colors.greenAccent,
            ),
            _buildStatCard(
              'MONTHLY SALES',
              '${monthSales.toInt()} DH',
              Icons.calendar_month_outlined,
              AppColors.accentGold,
            ),
            _buildStatCard(
              'TOTAL ORDERS',
              '$orderCount',
              Icons.receipt_long_outlined,
              Colors.blueAccent,
            ),
            _buildStatCard(
              'AVG ORDER VALUE',
              '${orderCount > 0 ? (totalSales / orderCount).toInt() : 0} DH',
              Icons.analytics_outlined,
              Colors.purpleAccent,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(
            value,
            style: GoogleFonts.poppins(fontSize: 32, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsPanel() {
    return Column(
      children: [
        _buildActionButton(
          'GENERATE MONTHLY PDF',
          Icons.picture_as_pdf_outlined,
          AppColors.accentGold,
          _isGenerating ? null : _generateAndPreviewPdf,
        ),
        const SizedBox(height: 20),
        _buildActionButton(
          'PURGE OLD DATA',
          Icons.delete_sweep_outlined,
          Colors.redAccent,
          _confirmPurge,
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.redAccent, size: 20),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  'Purging will delete all orders older than 30 days. Make sure to export your PDF first.',
                  style: TextStyle(
                    color: Colors.redAccent.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 15),
            Text(label, style: GoogleFonts.poppins(color: color, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Future<void> _generateAndPreviewPdf() async {
    setState(() => _isGenerating = true);
    try {
      final orders = await supabase
          .from('orders')
          .select()
          .order('created_at', ascending: true);
      final itemsResponse = await supabase.from('order_items').select();
      final allItems = itemsResponse as List;

      final pdf = pw.Document();

      // Calculate Top Items
      Map<String, int> itemCounts = {};
      for (var item in allItems) {
        String name = item['item_name'];
        int qty = item['quantity'];
        itemCounts[name] = (itemCounts[name] ?? 0) + qty;
      }
      var sortedItems = itemCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      var topItems = sortedItems.take(5).toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'PARIS FOOD - MONTHLY REPORT',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(DateFormat('MMMM yyyy').format(DateTime.now())),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Summary Section
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'FINANCIAL SUMMARY',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('Total Orders: ${orders.length}'),
                      pw.Text(
                        'Total Revenue: ${orders.fold(0.0, (sum, o) => sum + (o['order_total'] ?? 0))} DH',
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'TOP 5 SELLING ITEMS',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      ...topItems.map(
                        (e) => pw.Text('${e.key}: ${e.value} sold'),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 30),
              pw.Text(
                'DETAILED TRANSACTION LOG',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),

              pw.Table.fromTextArray(
                border: null,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellHeight: 30,
                columnWidths: {
                  0: const pw.FixedColumnWidth(80),
                  1: const pw.FixedColumnWidth(50),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FixedColumnWidth(70),
                },
                headers: <String>[
                  'DATE',
                  'TYPE / TABLE',
                  'ITEMS ORDERED',
                  'TOTAL',
                ],
                data: orders.map((o) {
                  final orderItems = allItems
                      .where((i) => i['order_id'] == o['id'])
                      .toList();
                  final itemsStr = orderItems
                      .map((i) => '${i['quantity']}x ${i['item_name']}')
                      .join('\n');

                  final type = (o['order_type'] ?? 'dining')
                      .toString()
                      .toLowerCase();
                  String typeDisplay = type.toUpperCase();
                  if (type == 'dining') {
                    typeDisplay = 'TABLE ${o['table_number']}';
                  }

                  return [
                    DateFormat(
                      'MM-dd HH:mm',
                    ).format(DateTime.parse(o['created_at'])),
                    typeDisplay,
                    itemsStr,
                    '${o['order_total']} DH',
                  ];
                }).toList(),
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );
    } catch (e) {
      debugPrint('Export Error: $e');
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _confirmPurge() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'PURGE OLD DATA?',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: const Text(
          'This action will permanently delete orders older than 30 days. Have you exported your report?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'PURGE NOW',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final oldDate = DateTime.now()
          .subtract(const Duration(days: 30))
          .toIso8601String();
      await supabase.from('orders').delete().lt('created_at', oldDate);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Old data purged successfully!')),
        );
        setState(() {}); // Refresh stats
      }
    }
  }
}

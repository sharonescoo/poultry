
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/api_service.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late Future<List<dynamic>> _reportsFuture;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedPeriod = 'Custom Range';

  static const Color primaryGreen = Color(0xFF174D35);
  static const Color lightGreen = Color(0xFFE8F3EC);

  @override
  void initState() {
    super.initState();
    _reportsFuture = _loadReports();
  }

  Future<List<dynamic>> _loadReports({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final queryParameters = <String, String>{};

    if (startDate != null) {
      queryParameters['start_date'] =
          startDate.toIso8601String().split('T')[0];
    }

    if (endDate != null) {
      queryParameters['end_date'] =
          endDate.toIso8601String().split('T')[0];
    }

    final queryString = queryParameters.isEmpty
        ? ''
        : '?${Uri(queryParameters: queryParameters).query}';

    final results = await Future.wait([
      ApiService.getData('/reports/summary'),
      ApiService.getData('/reports/production$queryString'),
      ApiService.getData('/reports/supplies'),
      ApiService.getData('/reports/financial$queryString'),
    ]);

    return results;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _pickStartDate() async {
    final today = _dateOnly(DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: DateTime(2020),
      lastDate: _endDate ?? today,
      helpText: 'SELECT START DATE',
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
        _selectedPeriod = 'Custom Range';
      });
    }
  }

  Future<void> _pickEndDate() async {
    final today = _dateOnly(DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? today,
      firstDate: _startDate ?? DateTime(2020),
      lastDate: today,
      helpText: 'SELECT END DATE',
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
        _selectedPeriod = 'Custom Range';
      });
    }
  }

  void _selectQuickPeriod(String period) {
    final today = _dateOnly(DateTime.now());

    setState(() {
      _selectedPeriod = period;

      switch (period) {
        case 'Today':
          _startDate = today;
          _endDate = today;
          break;

        case 'This Week':
          final difference = today.weekday - DateTime.monday;
          _startDate = today.subtract(Duration(days: difference));
          _endDate = today;
          break;

        case 'This Month':
          _startDate = DateTime(today.year, today.month, 1);
          _endDate = today;
          break;

        case 'Last 7 Days':
          _startDate = today.subtract(const Duration(days: 6));
          _endDate = today;
          break;

        case 'Last 30 Days':
          _startDate = today.subtract(const Duration(days: 29));
          _endDate = today;
          break;
      }
    });
  }

  void _applyFilter() {
    if (_startDate != null &&
        _endDate != null &&
        _startDate!.isAfter(_endDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Start Date cannot be later than End Date.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _reportsFuture = _loadReports(
        startDate: _startDate,
        endDate: _endDate,
      );
    });
  }

  void _resetFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedPeriod = 'Custom Range';
      _reportsFuture = _loadReports();
    });
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFDCE7DF),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: primaryGreen,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _formatDate(date),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: primaryGreen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickFilter(String label) {
    final isSelected = _selectedPeriod == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: primaryGreen,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : primaryGreen,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: isSelected
            ? primaryGreen
            : const Color(0xFFDCE7DF),
      ),
      onSelected: (_) => _selectQuickPeriod(label),
    );
  }

  Widget _buildDateFilterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFD7E8DC),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report Period',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Choose the date range for your reports',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              _buildDateField(
                label: 'START DATE',
                date: _startDate,
                icon: Icons.calendar_today,
                onTap: _pickStartDate,
              ),
              const SizedBox(width: 10),
              _buildDateField(
                label: 'END DATE',
                date: _endDate,
                icon: Icons.event_available,
                onTap: _pickEndDate,
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            'Quick Date Selection',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: primaryGreen,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: [
              _buildQuickFilter('Today'),
              _buildQuickFilter('This Week'),
              _buildQuickFilter('This Month'),
              _buildQuickFilter('Last 7 Days'),
              _buildQuickFilter('Last 30 Days'),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _applyFilter,
                  icon: const Icon(Icons.filter_alt),
                  label: const Text('Apply Filter'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _resetFilter,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryGreen,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    side: const BorderSide(
                      color: primaryGreen,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportReportsToPdf(
    dynamic summary,
    dynamic production,
    dynamic supplies,
    dynamic financial,
  ) async {
    final pdf = pw.Document();

    final reportDate =
        DateTime.now().toString().split(' ')[0];

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'POULTRY FARM MONITORING SYSTEM',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Farm Reports'),
              pw.Text('Report Date: $reportDate'),
              pw.Text(
                'Period: ${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
              ),
              pw.Divider(),

              pw.SizedBox(height: 15),
              pw.Text(
                'FARM OVERVIEW',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Total Chickens: ${summary['total_chickens']}',
              ),
              pw.Text(
                'Poultry Batches: ${summary['total_poultry_batches']}',
              ),

              pw.SizedBox(height: 20),
              pw.Text(
                'PRODUCTION SUMMARY',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Trays Collected: ${production['total_trays_collected']}',
              ),
              pw.Text(
                'Loose Eggs: ${production['total_loose_eggs']}',
              ),

              pw.SizedBox(height: 20),
              pw.Text(
                'SUPPLIES SUMMARY',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Supply Items: ${supplies['total_supply_items']}',
              ),
              pw.Text(
                'Low Stock Items: ${supplies['low_stock_count']}',
              ),

              pw.SizedBox(height: 20),
              pw.Text(
                'FINANCIAL SUMMARY',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Total Income: PHP ${financial['total_income']}',
              ),
              pw.Text(
                'Total Expenses: PHP ${financial['total_expenses']}',
              ),
              pw.Text(
                'Remaining Balance: PHP ${financial['remaining_balance']}',
              ),

              pw.Spacer(),
              pw.Divider(),
              pw.Text(
                'Generated by Poultry Farm Monitoring System',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  Widget _buildReportCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: title == 'Total Chickens'
            ? const Text(
                '🐔',
                style: TextStyle(fontSize: 30),
              )
            : Icon(
                icon,
                size: 30,
                color: primaryGreen,
              ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _reportsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Error: ${snapshot.error}'),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.length < 4) {
          return const Center(
            child: Text('Unable to load reports.'),
          );
        }

        final summary = snapshot.data![0];
        final production = snapshot.data![1];
        final supplies = snapshot.data![2];
        final financial = snapshot.data![3];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    '📊',
                    style: TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Farm Reports',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _exportReportsToPdf(
                        summary,
                        production,
                        supplies,
                        financial,
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    tooltip: 'Export Reports to PDF',
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _reportsFuture = _loadReports(
                          startDate: _startDate,
                          endDate: _endDate,
                        );
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh Reports',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildDateFilterCard(),

              const SizedBox(height: 24),

              const Text(
                'Farm Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),

              const SizedBox(height: 12),

              _buildReportCard(
                'Total Chickens',
                summary['total_chickens'].toString(),
                Icons.pets,
              ),
              _buildReportCard(
                'Poultry Batches',
                summary['total_poultry_batches'].toString(),
                Icons.inventory,
              ),
              _buildReportCard(
                'Trays Collected',
                production['total_trays_collected'].toString(),
                Icons.shopping_basket,
              ),
              _buildReportCard(
                'Loose Eggs',
                production['total_loose_eggs'].toString(),
                Icons.egg_alt,
              ),
              _buildReportCard(
                'Supply Items',
                supplies['total_supply_items'].toString(),
                Icons.inventory_2,
              ),
              _buildReportCard(
                'Low Stock Items',
                supplies['low_stock_count'].toString(),
                Icons.warning,
              ),

              const SizedBox(height: 20),

              const Row(
                children: [
                  Text(
                    '💰',
                    style: TextStyle(fontSize: 24),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Financial Summary',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _buildReportCard(
                'Total Income',
                '₱${financial['total_income']}',
                Icons.trending_up,
              ),
              _buildReportCard(
                'Total Expenses',
                '₱${financial['total_expenses']}',
                Icons.trending_down,
              ),
              _buildReportCard(
                'Remaining Balance',
                '₱${financial['remaining_balance']}',
                Icons.account_balance_wallet,
              ),
            ],
          ),
        );
      },
    );
  }
}

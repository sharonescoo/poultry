
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FeedConsumptionPage extends StatefulWidget {
  const FeedConsumptionPage({super.key});

  @override
  State<FeedConsumptionPage> createState() =>
      _FeedConsumptionPageState();
}

class _FeedConsumptionPageState extends State<FeedConsumptionPage> {
  late Future<List<Map<String, dynamic>>> _recordsFuture;

  final quantityUsedController = TextEditingController();
  final unitController = TextEditingController();
  final consumptionDateController = TextEditingController();
  final notesController = TextEditingController();

  final searchController = TextEditingController();

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _recordsFuture = _loadRecords();
  }

  @override
  void dispose() {
    quantityUsedController.dispose();
    unitController.dispose();
    consumptionDateController.dispose();
    notesController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _loadRecords() async {
    final result =
        await ApiService.getData('/supplies/consumption');

    List<dynamic> supplies = [];

    try {
      final supplyResult = await ApiService.getData('/supplies/');
      if (supplyResult is List) {
        supplies = supplyResult;
      }
    } catch (_) {
      // Records can still be displayed if supplies cannot load.
    }

    final supplyNames = <int, String>{};

    for (final supply in supplies) {
      if (supply is Map) {
        final id = int.tryParse(supply['id'].toString());
        if (id != null) {
          supplyNames[id] =
              supply['supply_name']?.toString() ?? 'Unknown Supply';
        }
      }
    }

    if (result is! List) return [];

    return result.map<Map<String, dynamic>>((item) {
      final record = Map<String, dynamic>.from(item as Map);

      final supplyId =
          int.tryParse(record['farm_supply_id'].toString());

      record['display_supply_name'] = supplyId != null
          ? supplyNames[supplyId] ?? 'Supply #$supplyId'
          : 'Unknown Supply';

      return record;
    }).toList();
  }

  Future<void> _refreshRecords() async {
    final future = _loadRecords();

    setState(() {
      _recordsFuture = future;
    });

    await future;
  }

  Future<List<dynamic>> _getSupplies() async {
    final result = await ApiService.getData('/supplies/');

    if (result is List) return result;

    return [];
  }

  Future<void> _showAddConsumptionDialog() async {
    final formKey = GlobalKey<FormState>();

    quantityUsedController.clear();
    unitController.clear();
    notesController.clear();

    consumptionDateController.text =
        DateTime.now().toString().split(' ')[0];

    int? selectedSupplyId;

    List<dynamic> supplies;

    try {
      supplies = await _getSupplies();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load supplies: $e')),
      );
      return;
    }

    if (!mounted) return;

    if (supplies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active farm supplies available.'),
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.grass_rounded,
                    color: Color(0xFF558B2F),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Record Feed Consumption',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 430,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<int>(
                          value: selectedSupplyId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Farm Supply',
                            prefixIcon:
                                const Icon(Icons.inventory_2_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: supplies.map((supply) {
                            final id =
                                int.tryParse(supply['id'].toString());

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                supply['supply_name'].toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).where((item) => item.value != null).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedSupplyId = value;

                              final selected = supplies.firstWhere(
                                (s) =>
                                    int.tryParse(s['id'].toString()) ==
                                    value,
                              );

                              unitController.text =
                                  selected['unit'].toString();
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a farm supply';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: quantityUsedController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Quantity Used',
                            hintText: 'Enter quantity',
                            prefixIcon:
                                const Icon(Icons.scale_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            final quantity =
                                double.tryParse(value ?? '');

                            if (quantity == null || quantity <= 0) {
                              return 'Enter a valid quantity';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: unitController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Unit',
                            prefixIcon:
                                const Icon(Icons.straighten_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: consumptionDateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Consumption Date',
                            prefixIcon:
                                const Icon(Icons.calendar_today_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onTap: () async {
                            final selectedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.tryParse(
                                    consumptionDateController.text,
                                  ) ??
                                  DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );

                            if (selectedDate != null) {
                              consumptionDateController.text =
                                  selectedDate.toString().split(' ')[0];
                            }
                          },
                          validator: (value) {
                            if (value == null ||
                                DateTime.tryParse(value) == null) {
                              return 'Select a valid date';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Notes (Optional)',
                            hintText: 'Add additional information...',
                            prefixIcon:
                                const Icon(Icons.notes_rounded),
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  icon: isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(isSaving ? 'Saving...' : 'Save Record'),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            await ApiService.postData(
                              '/supplies/consumption',
                              {
                                'farm_supply_id': selectedSupplyId,
                                'quantity_used': double.parse(
                                  quantityUsedController.text,
                                ),
                                'unit': unitController.text,
                                'consumption_date':
                                    consumptionDateController.text,
                                'notes': notesController.text,
                              },
                            );

                            if (!mounted) return;

                            Navigator.pop(dialogContext);

                            await _refreshRecords();

                            if (!mounted) return;

                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Feed consumption recorded successfully!',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });

                            if (!mounted) return;

                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> record) {
    final supplyName =
        record['display_supply_name']?.toString() ?? 'Unknown Supply';

    final quantity = record['quantity_used']?.toString() ?? '0';
    final unit = record['unit']?.toString() ?? '';
    final date = record['consumption_date']?.toString() ?? '';
    final notes = record['notes']?.toString() ?? '';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3E3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.grass_rounded,
                    color: Color(0xFF558B2F),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Feed consumption record',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3E3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Recorded',
                    style: TextStyle(
                      color: Color(0xFF558B2F),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QUANTITY USED',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$quantity $unit',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: Color(0xFF558B2F),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      date,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_rounded,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      notes,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Feed Consumption',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshRecords,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search feed consumption...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _recordsFuture,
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
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Unable to load feed consumption records.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _refreshRecords,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final records = snapshot.data ?? [];

                final filteredRecords = records.where((record) {
                  final name =
                      record['display_supply_name']
                          ?.toString()
                          .toLowerCase() ??
                      '';

                  final date =
                      record['consumption_date']
                          ?.toString()
                          .toLowerCase() ??
                      '';

                  final notes =
                      record['notes']?.toString().toLowerCase() ?? '';

                  return name.contains(searchQuery) ||
                      date.contains(searchQuery) ||
                      notes.contains(searchQuery);
                }).toList();

                if (records.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.grass_rounded,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No Feed Consumption Records',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Start recording your farm feed usage.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (filteredRecords.isEmpty) {
                  return const Center(
                    child: Text('No matching records found.'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshRecords,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    itemCount: filteredRecords.length,
                    itemBuilder: (context, index) {
                      return _buildRecordCard(
                        filteredRecords[index],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddConsumptionDialog,
        backgroundColor: const Color(0xFF558B2F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Consumption'),
      ),
    );
  }
}

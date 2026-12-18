
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PoultryInventoryPage extends StatefulWidget {
  const PoultryInventoryPage({super.key});

  @override
  State<PoultryInventoryPage> createState() =>
      _PoultryInventoryPageState();
}

class _PoultryInventoryPageState extends State<PoultryInventoryPage> {
  static const Color forestGreen = Color(0xFF174D35);
  static const Color freshGreen = Color(0xFF2E8B57);
  static const Color backgroundColor = Color(0xFFF5F8F5);

  late Future<dynamic> _recordsFuture;

  String _searchQuery = '';
  String _selectedBreed = 'All Breeds';

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _recordsFuture = ApiService.getData('/poultry/');
  }

  Future<void> _refreshRecords() async {
    setState(_loadRecords);
    try {
      await _recordsFuture;
    } catch (_) {}
  }

  int _number(dynamic value) =>
      int.tryParse(value?.toString() ?? '') ?? 0;

  Future<void> _showPoultryDialog({
    Map<String, dynamic>? record,
  }) async {
    final isEditing = record != null;
    final formKey = GlobalKey<FormState>();

    final batchCodeController = TextEditingController(
      text: record?['batch_code']?.toString() ?? '',
    );
    final breedController = TextEditingController(
      text: record?['breed']?.toString() ?? '',
    );
    final initialQuantityController = TextEditingController(
      text: record?['initial_quantity']?.toString() ?? '',
    );
    final currentQuantityController = TextEditingController(
      text: record?['current_quantity']?.toString() ?? '',
    );
    final dateReceivedController = TextEditingController(
      text: record?['date_received']?.toString().split('T').first ??
          DateTime.now().toIso8601String().split('T').first,
    );
    final notesController = TextEditingController(
      text: record?['notes']?.toString() ?? '',
    );

    bool saving = false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.agriculture_rounded,
                    color: forestGreen,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Poultry Batch' : 'Add Poultry Batch',
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _formField(
                          controller: batchCodeController,
                          label: 'Batch Code',
                          icon: Icons.qr_code_rounded,
                        ),
                        const SizedBox(height: 13),
                        _formField(
                          controller: breedController,
                          label: 'Breed',
                          icon: Icons.agriculture_rounded,
                        ),
                        const SizedBox(height: 13),
                        _formField(
                          controller: initialQuantityController,
                          label: 'Initial Quantity',
                          icon: Icons.groups_outlined,
                          numberOnly: true,
                        ),
                        const SizedBox(height: 13),
                        _formField(
                          controller: currentQuantityController,
                          label: 'Current Quantity',
                          icon: Icons.agriculture_rounded,
                          numberOnly: true,
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: dateReceivedController,
                          decoration: _inputDecoration(
                            'Date Received (YYYY-MM-DD)',
                            Icons.calendar_today_outlined,
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^\d{4}-\d{2}-\d{2}$')
                                    .hasMatch(value.trim())) {
                              return 'Use YYYY-MM-DD format';
                            }
                            try {
                              final date = DateTime.parse(value.trim());
                              if (date.toIso8601String().split('T').first !=
                                  value.trim()) {
                                return 'Enter a valid date';
                              }
                            } catch (_) {
                              return 'Enter a valid date';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: _inputDecoration(
                            'Notes (Optional)',
                            Icons.notes_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: forestGreen,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          final initial =
                              int.parse(initialQuantityController.text);
                          final current =
                              int.parse(currentQuantityController.text);

                          if (initial <= 0) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Initial quantity must be greater than zero.',
                                ),
                              ),
                            );
                            return;
                          }

                          if (current < 0 || current > initial) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Current quantity must be between 0 and initial quantity.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() => saving = true);

                          final data = {
                            'batch_code': batchCodeController.text.trim(),
                            'breed': breedController.text.trim(),
                            'initial_quantity': initial,
                            'current_quantity': current,
                            'date_received':
                                dateReceivedController.text.trim(),
                            'notes': notesController.text.trim(),
                          };

                          try {
                            if (isEditing) {
                              await ApiService.putData(
                                '/poultry/${record['id']}',
                                data,
                              );
                            } else {
                              await ApiService.postData('/poultry/', data);
                            }

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext, true);
                          } catch (e) {
                            setDialogState(() => saving = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save poultry: $e'),
                              ),
                            );
                          }
                        },
                  icon: saving
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(isEditing ? 'Update Batch' : 'Save Batch'),
                ),
              ],
            );
          },
        );
      },
    );

    batchCodeController.dispose();
    breedController.dispose();
    initialQuantityController.dispose();
    currentQuantityController.dispose();
    dateReceivedController.dispose();
    notesController.dispose();

    if (result == true && mounted) {
      await _refreshRecords();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Poultry batch updated successfully!'
                : 'Poultry batch added successfully!',
          ),
        ),
      );
    }
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool numberOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType:
          numberOnly ? TextInputType.number : TextInputType.text,
      decoration: _inputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }
        if (numberOnly) {
          final number = int.tryParse(value);
          if (number == null || number < 0) {
            return 'Enter a valid non-negative number';
          }
        }
        return null;
      },
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: forestGreen),
      filled: true,
      fillColor: backgroundColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: freshGreen, width: 1.5),
      ),
    );
  }

  Future<void> _showDeletePoultryDialog(
    Map<String, dynamic> record,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Poultry Batch'),
          content: Text(
            'Are you sure you want to delete batch '
            '${record['batch_code']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteData('/poultry/${record['id']}');
      await _refreshRecords();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Poultry batch deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete poultry: $e')),
      );
    }
  }

  Widget _buildFilters(List<dynamic> records) {
    final breeds = <String>{};

    for (final item in records) {
      final record = Map<String, dynamic>.from(item as Map);
      final breed = record['breed']?.toString().trim() ?? '';
      if (breed.isNotEmpty) breeds.add(breed);
    }

    final options = ['All Breeds', ...breeds.toList()..sort()];

    if (!options.contains(_selectedBreed)) {
      _selectedBreed = 'All Breeds';
    }

    return Column(
      children: [
        TextField(
          onChanged: (value) {
            setState(() => _searchQuery = value.trim().toLowerCase());
          },
          decoration: InputDecoration(
            hintText: 'Search batch code or breed...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: forestGreen,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: freshGreen),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.filter_list_rounded, color: forestGreen),
            const SizedBox(width: 8),
            const Text(
              'Breed:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedBreed,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                items: options.map((breed) {
                  return DropdownMenuItem(
                    value: breed,
                    child: Text(
                      breed,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedBreed = value);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBatchCard(Map<String, dynamic> record) {
    final initial = _number(record['initial_quantity']);
    final current = _number(record['current_quantity']);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3EC),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(
                  child: Text('🐔', style: TextStyle(fontSize: 27)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['batch_code']?.toString() ?? 'No Batch Code',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: forestGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record['breed']?.toString() ?? 'Unknown Breed',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Batch actions',
                onSelected: (value) {
                  if (value == 'edit') {
                    _showPoultryDialog(record: record);
                  } else if (value == 'delete') {
                    _showDeletePoultryDialog(record);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, color: forestGreen),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 17),
          const Divider(height: 1),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _batchDetail(
                  'Initial Quantity',
                  initial.toString(),
                  Icons.groups_outlined,
                ),
              ),
              Expanded(
                child: _batchDetail(
                  'Current Quantity',
                  current.toString(),
                  Icons.agriculture_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Date Received: ${record['date_received']?.toString().split('T').first ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          if (record['notes'] != null &&
              record['notes'].toString().trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Notes: ${record['notes']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _batchDetail(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: freshGreen),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: forestGreen,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: FutureBuilder<dynamic>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: forestGreen),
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
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load poultry inventory',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    FilledButton.icon(
                      onPressed: _refreshRecords,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<dynamic> records = snapshot.data is List
              ? snapshot.data as List<dynamic>
              : [];

          final filteredRecords = records.where((item) {
            final record = Map<String, dynamic>.from(item as Map);
            final batchCode =
                record['batch_code']?.toString().toLowerCase() ?? '';
            final breed =
                record['breed']?.toString().toLowerCase() ?? '';

            final matchesSearch =
                batchCode.contains(_searchQuery) ||
                breed.contains(_searchQuery);

            final matchesBreed = _selectedBreed == 'All Breeds' ||
                record['breed']?.toString() == _selectedBreed;

            return matchesSearch && matchesBreed;
          }).toList();

          return RefreshIndicator(
            color: freshGreen,
            onRefresh: _refreshRecords,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(22),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Poultry Inventory',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: forestGreen,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Manage your poultry batches and inventory records.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: _refreshRecords,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: forestGreen,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _showPoultryDialog(),
                      style: FilledButton.styleFrom(
                        backgroundColor: freshGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text('Add Poultry'),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Text(
                  'Poultry Batches',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: forestGreen,
                  ),
                ),
                const SizedBox(height: 13),
                _buildFilters(records),
                const SizedBox(height: 18),
                if (filteredRecords.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 40,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('🐔', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          records.isEmpty
                              ? 'No poultry batches registered yet.'
                              : 'No matching poultry batches found.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (records.isEmpty) ...[
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => _showPoultryDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add First Batch'),
                          ),
                        ],
                      ],
                    ),
                  )
                else ...[
                  Text(
                    '${filteredRecords.length} batch(es) found',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...filteredRecords.map(
                    (item) => _buildBatchCard(
                      Map<String, dynamic>.from(item as Map),
                    ),
                  ),
                ],
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}

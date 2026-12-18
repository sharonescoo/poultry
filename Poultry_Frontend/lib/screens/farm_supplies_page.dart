
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FarmSuppliesPage extends StatefulWidget {
  const FarmSuppliesPage({super.key});

  @override
  State<FarmSuppliesPage> createState() => _FarmSuppliesPageState();
}

class _FarmSuppliesPageState extends State<FarmSuppliesPage> {
  static const Color forestGreen = Color(0xFF174D35);
  static const Color freshGreen = Color(0xFF2E8B57);
  static const Color backgroundColor = Color(0xFFF5F8F5);

  late Future<dynamic> _recordsFuture;

  bool _showArchived = false;
  String _searchQuery = '';
  String _selectedCategory = 'All Categories';
  String _selectedStockStatus = 'All Status';

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _recordsFuture = ApiService.getData(
      _showArchived ? '/supplies/archived' : '/supplies/',
    );
  }

  Future<void> _refreshRecords() async {
    setState(_loadRecords);

    try {
      await _recordsFuture;
    } catch (_) {}
  }

  double _getQuantity(Map<String, dynamic> record) {
    return _parseNumber(record['quantity_available']);
  }

  double _getReorderLevel(Map<String, dynamic> record) {
    return _parseNumber(record['reorder_level']);
  }

  double _parseNumber(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString().trim()) ?? 0;
  }

  String _formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _getStockStatus(Map<String, dynamic> record) {
    final quantity = _getQuantity(record);
    final reorderLevel = _getReorderLevel(record);

    if (quantity <= 0) return 'Out of Stock';
    if (quantity <= reorderLevel) return 'Low Stock';

    return 'In Stock';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Out of Stock':
        return Colors.red;
      case 'Low Stock':
        return Colors.orange.shade800;
      default:
        return freshGreen;
    }
  }

  Future<void> _showSupplyDialog({
    Map<String, dynamic>? record,
  }) async {
    final formKey = GlobalKey<FormState>();
    final isEditing = record != null;

    final supplyNameController = TextEditingController(
      text: record?['supply_name']?.toString() ?? '',
    );
    final categoryController = TextEditingController(
      text: record?['category']?.toString() ?? '',
    );
    final quantityController = TextEditingController(
      text: record == null
          ? ''
          : _formatQuantity(_getQuantity(record)),
    );
    final unitController = TextEditingController(
      text: record?['unit']?.toString() ?? '',
    );
    final reorderLevelController = TextEditingController(
      text: record == null
          ? '0'
          : _formatQuantity(_getReorderLevel(record)),
    );
    final notesController = TextEditingController(
      text: record?['notes']?.toString() ?? '',
    );

    bool saving = false;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_rounded,
                      color: forestGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit Supply' : 'Add New Supply',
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
                            controller: supplyNameController,
                            label: 'Supply Name',
                            icon: Icons.inventory_2_outlined,
                          ),
                          const SizedBox(height: 14),
                          _formField(
                            controller: categoryController,
                            label: 'Category',
                            icon: Icons.category_outlined,
                          ),
                          const SizedBox(height: 14),
                          _formField(
                            controller: quantityController,
                            label: 'Quantity Available',
                            icon: Icons.numbers_rounded,
                            numberOnly: true,
                          ),
                          const SizedBox(height: 14),
                          _formField(
                            controller: unitController,
                            label: 'Unit (kg, sacks, pieces)',
                            icon: Icons.scale_outlined,
                          ),
                          const SizedBox(height: 14),
                          _formField(
                            controller: reorderLevelController,
                            label: 'Reorder Level',
                            icon: Icons.warning_amber_rounded,
                            numberOnly: true,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: notesController,
                            maxLines: 3,
                            decoration: _inputDecoration(
                              'Notes (Optional)',
                              Icons.notes_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actionsPadding:
                    const EdgeInsets.fromLTRB(20, 0, 20, 18),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: forestGreen,
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            setDialogState(() => saving = true);

                            final data = {
                              'supply_name':
                                  supplyNameController.text.trim(),
                              'category':
                                  categoryController.text.trim(),
                              'quantity_available':
                                  _parseNumber(quantityController.text),
                              'unit': unitController.text.trim(),
                              'reorder_level':
                                  _parseNumber(reorderLevelController.text),
                              'notes':
                                  notesController.text.trim().isEmpty
                                      ? null
                                      : notesController.text.trim(),
                            };

                            try {
                              if (isEditing) {
                                await ApiService.putData(
                                  '/supplies/${record['id']}',
                                  data,
                                );
                              } else {
                                await ApiService.postData(
                                  '/supplies/',
                                  data,
                                );
                              }

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              await _refreshRecords();

                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'Supply updated successfully!'
                                        : 'Supply added successfully!',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() => saving = false);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to save supply: $e'),
                                ),
                              );
                            }
                          },
                    icon: saving
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      isEditing ? 'Update Supply' : 'Save Supply',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      supplyNameController.dispose();
      categoryController.dispose();
      quantityController.dispose();
      unitController.dispose();
      reorderLevelController.dispose();
      notesController.dispose();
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
      keyboardType: numberOnly
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: _inputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }

        if (numberOnly) {
          final number = double.tryParse(value.trim());

          if (number == null || !number.isFinite || number < 0) {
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
        borderSide: const BorderSide(
          color: freshGreen,
          width: 1.5,
        ),
      ),
    );
  }

  Future<void> _archiveSupply(
    Map<String, dynamic> record,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Archive Supply'),
          content: Text(
            'Move ${record['supply_name']} to archived supplies?',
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
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteData('/supplies/${record['id']}');
      await _refreshRecords();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Supply archived successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to archive supply: $e')),
      );
    }
  }

  Future<void> _restoreSupply(
    Map<String, dynamic> record,
  ) async {
    try {
      await ApiService.postData(
        '/supplies/${record['id']}/restore',
        {},
      );

      await _refreshRecords();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Supply restored successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to restore supply: $e')),
      );
    }
  }

  Widget _summaryCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 145),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: forestGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<dynamic> records) {
    int lowStock = 0;
    int outOfStock = 0;
    int normalStock = 0;

    for (final item in records) {
      final record = Map<String, dynamic>.from(item);
      final status = _getStockStatus(record);

      if (status == 'Low Stock') {
        lowStock++;
      } else if (status == 'Out of Stock') {
        outOfStock++;
      } else {
        normalStock++;
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 500 ? 2 : 4;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        final cards = [
          _summaryCard(
            title: 'Total Supplies',
            value: records.length,
            icon: Icons.inventory_2_rounded,
            color: forestGreen,
            subtitle: 'Active inventory items',
          ),
          _summaryCard(
            title: 'In Stock',
            value: normalStock,
            icon: Icons.check_circle_outline,
            color: freshGreen,
            subtitle: 'Stock is sufficient',
          ),
          _summaryCard(
            title: 'Low Stock',
            value: lowStock,
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            subtitle: 'Reorder recommended',
          ),
          _summaryCard(
            title: 'Out of Stock',
            value: outOfStock,
            icon: Icons.remove_circle_outline,
            color: Colors.red,
            subtitle: 'No available quantity',
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(width: cardWidth, child: card);
          }).toList(),
        );
      },
    );
  }

  Widget _buildSupplyCard(Map<String, dynamic> record) {
    final quantity = _getQuantity(record);
    final reorderLevel = _getReorderLevel(record);
    final status = _getStockStatus(record);
    final statusColor = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3EC),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: forestGreen,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['supply_name']?.toString() ?? 'Unnamed Supply',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: forestGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record['category']?.toString() ?? 'Uncategorized',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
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
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _detailItem(
                    'Available Quantity',
                    '${_formatQuantity(quantity)} ${record['unit'] ?? ''}',
                    Icons.scale_rounded,
                  ),
                ),
                Container(
                  height: 35,
                  width: 1,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: _detailItem(
                    'Reorder Level',
                    _formatQuantity(reorderLevel),
                    Icons.notifications_active_outlined,
                  ),
                ),
              ],
            ),
          ),
          if (record['notes'] != null &&
              record['notes'].toString().trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Notes: ${record['notes']}',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1),
          Row(
            children: [
              Text(
                'Supply ID: ${record['id']}',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              if (_showArchived)
                TextButton.icon(
                  onPressed: () => _restoreSupply(record),
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Restore'),
                  style: TextButton.styleFrom(
                    foregroundColor: freshGreen,
                  ),
                )
              else ...[
                IconButton(
                  tooltip: 'Edit Supply',
                  onPressed: () => _showSupplyDialog(record: record),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: forestGreen,
                  ),
                ),
                IconButton(
                  tooltip: 'Archive Supply',
                  onPressed: () => _archiveSupply(record),
                  icon: const Icon(
                    Icons.archive_outlined,
                    color: Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: freshGreen),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: forestGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(List<dynamic> records) {
    final categories = <String>{};

    for (final item in records) {
      final record = Map<String, dynamic>.from(item);
      final category = record['category']?.toString().trim() ?? '';

      if (category.isNotEmpty) categories.add(category);
    }

    final categoryOptions = [
      'All Categories',
      ...categories.toList()..sort(),
    ];

    const statusOptions = [
      'All Status',
      'In Stock',
      'Low Stock',
      'Out of Stock',
    ];

    final selectedCategory = categoryOptions.contains(_selectedCategory)
        ? _selectedCategory
        : 'All Categories';

    final selectedStatus = statusOptions.contains(_selectedStockStatus)
        ? _selectedStockStatus
        : 'All Status';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) {
            setState(() => _searchQuery = value.trim().toLowerCase());
          },
          decoration: InputDecoration(
            hintText: 'Search supplies...',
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
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            Widget buildFilter({
              required String label,
              required String value,
              required List<String> options,
              required ValueChanged<String?> onChanged,
              required Color Function(String) colorFor,
            }) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: value,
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
                        borderSide:
                            BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    items: options.map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(
                          option,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorFor(option),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: onChanged,
                  ),
                ],
              );
            }

            final categoryFilter = buildFilter(
              label: 'Category',
              value: selectedCategory,
              options: categoryOptions,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
              colorFor: (_) => forestGreen,
            );

            final statusFilter = buildFilter(
              label: 'Stock Status',
              value: selectedStatus,
              options: statusOptions,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStockStatus = value);
                }
              },
              colorFor: (status) {
                if (status == 'Out of Stock') return Colors.red;
                if (status == 'Low Stock') return Colors.orange.shade800;
                if (status == 'In Stock') return freshGreen;
                return forestGreen;
              },
            );

            if (constraints.maxWidth < 500) {
              return Column(
                children: [
                  categoryFilter,
                  const SizedBox(height: 12),
                  statusFilter,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: categoryFilter),
                const SizedBox(width: 12),
                Expanded(child: statusFilter),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Text('🌾', style: TextStyle(fontSize: 25)),
            SizedBox(width: 10),
            Text(
              'Farm Supplies',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshRecords,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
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
                      'Unable to load farm supplies',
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
            final record = Map<String, dynamic>.from(item);

            final name =
                record['supply_name']?.toString().toLowerCase() ?? '';
            final category =
                record['category']?.toString().toLowerCase() ?? '';

            final matchesSearch =
                name.contains(_searchQuery) ||
                category.contains(_searchQuery);

            final matchesCategory =
                _selectedCategory == 'All Categories' ||
                record['category']?.toString() == _selectedCategory;

            final stockStatus = _getStockStatus(record);

            final matchesStockStatus =
                _selectedStockStatus == 'All Status' ||
                stockStatus == _selectedStockStatus;

            return matchesSearch &&
                matchesCategory &&
                matchesStockStatus;
          }).toList();

          return RefreshIndicator(
            color: freshGreen,
            onRefresh: _refreshRecords,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inventory Management',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: forestGreen,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Monitor and manage your farm supplies.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_showArchived)
                      FilledButton.icon(
                        onPressed: () => _showSupplyDialog(),
                        style: FilledButton.styleFrom(
                          backgroundColor: freshGreen,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text('Add Supply'),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _viewTab(
                          label: 'Active Inventory',
                          icon: Icons.inventory_2_outlined,
                          selected: !_showArchived,
                          onTap: () {
                            setState(() {
                              _showArchived = false;
                              _selectedCategory = 'All Categories';
                              _selectedStockStatus = 'All Status';
                              _searchQuery = '';
                              _loadRecords();
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: _viewTab(
                          label: 'Archived',
                          icon: Icons.archive_outlined,
                          selected: _showArchived,
                          onTap: () {
                            setState(() {
                              _showArchived = true;
                              _selectedCategory = 'All Categories';
                              _selectedStockStatus = 'All Status';
                              _searchQuery = '';
                              _loadRecords();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (!_showArchived) ...[
                  _buildSummary(records),
                  const SizedBox(height: 22),
                ],
                Text(
                  _showArchived ? 'Archived Supplies' : 'Supply Inventory',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: forestGreen,
                  ),
                ),
                const SizedBox(height: 12),
                _buildSearchAndFilters(records),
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
                        Icon(
                          _showArchived
                              ? Icons.archive_outlined
                              : Icons.inventory_2_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          records.isEmpty
                              ? (_showArchived
                                  ? 'No archived supplies.'
                                  : 'No farm supplies yet.')
                              : 'No matching supplies found.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Text(
                        '${filteredRecords.length} item(s) found',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...filteredRecords.map(
                    (item) => _buildSupplyCard(
                      Map<String, dynamic>.from(item),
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

  Widget _viewTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? forestGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : Colors.grey.shade600,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

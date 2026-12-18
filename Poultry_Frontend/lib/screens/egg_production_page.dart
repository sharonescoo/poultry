
import 'package:flutter/material.dart';
import '../services/api_service.dart';

const Color eggGreen = Color(0xFF174D35);
const Color eggFreshGreen = Color(0xFF2E8B57);
const Color eggBackground = Color(0xFFF5F8F5);
const Color eggDarkText = Color(0xFF26352B);
const Color eggMutedText = Color(0xFF7B897F);

class EggProductionPage extends StatefulWidget {
  const EggProductionPage({super.key});

  @override
  State<EggProductionPage> createState() => _EggProductionPageState();
}

class _EggProductionPageState extends State<EggProductionPage> {
  late Future<dynamic> _recordsFuture;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadRecords() {
    _recordsFuture = ApiService.getData('/production');
  }

  Future<void> _refreshRecords() async {
    setState(() {
      _loadRecords();
    });
    await _recordsFuture;
  }

  int _number(dynamic value) {
    return (num.tryParse(value?.toString() ?? '') ?? 0).toInt();
  }

  List<dynamic> _filterRecords(List<dynamic> records) {
    final filtered = records.where((item) {
      final record = Map<String, dynamic>.from(item as Map);

      final date = record['production_date']?.toString() ?? '';
      final notes = record['notes']?.toString() ?? '';

      final matchesSearch = date.toLowerCase().contains(_searchQuery) ||
          notes.toLowerCase().contains(_searchQuery);

      final matchesDate = _selectedDate == null ||
          date == _selectedDate!.toIso8601String().split('T')[0];

      return matchesSearch && matchesDate;
    }).toList();

    filtered.sort((a, b) {
      final dateA = a['production_date']?.toString() ?? '';
      final dateB = b['production_date']?.toString() ?? '';
      return dateB.compareTo(dateA);
    });

    return filtered;
  }

  Future<void> _pickFilterDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: eggGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedDate = selected;
      });
    }
  }

  Future<void> _showEggDialog({
    Map<String, dynamic>? record,
  }) async {
    final formKey = GlobalKey<FormState>();

    final dateController = TextEditingController(
      text: record?['production_date']?.toString() ??
          DateTime.now().toIso8601String().split('T')[0],
    );

    final traysController = TextEditingController(
      text: record?['trays_collected']?.toString() ?? '',
    );

    final looseEggsController = TextEditingController(
      text: record?['loose_eggs']?.toString() ?? '',
    );

    final notesController = TextEditingController(
      text: record?['notes']?.toString() ?? '',
    );

    bool saving = false;
    final isEditing = record != null;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F3EB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('🥚', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Production' : 'Add Production',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: eggDarkText,
                      ),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: dateController,
                          decoration: _inputDecoration(
                            'Production Date (YYYY-MM-DD)',
                            Icons.calendar_today_rounded,
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^\d{4}-\d{2}-\d{2}$')
                                    .hasMatch(value)) {
                              return 'Use YYYY-MM-DD format';
                            }

                            try {
                              final parsed = DateTime.parse(value);
                              if (parsed.toIso8601String().split('T')[0] !=
                                  value) {
                                return 'Enter a valid date';
                              }
                            } catch (_) {
                              return 'Enter a valid date';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: traysController,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration(
                            'Trays Collected',
                            Icons.inventory_2_rounded,
                          ),
                          validator: (value) {
                            final number = int.tryParse(value ?? '');
                            if (number == null || number < 0) {
                              return 'Enter a valid number (0 or more)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: looseEggsController,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration(
                            'Loose Eggs',
                            Icons.egg_alt_rounded,
                          ),
                          validator: (value) {
                            final number = int.tryParse(value ?? '');
                            if (number == null || number < 0) {
                              return 'Enter a valid number (0 or more)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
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
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: eggGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            saving = true;
                          });

                          final data = {
                            'production_date': dateController.text.trim(),
                            'trays_collected':
                                int.parse(traysController.text),
                            'loose_eggs':
                                int.parse(looseEggsController.text),
                            'notes': notesController.text.trim().isEmpty
                                ? null
                                : notesController.text.trim(),
                          };

                          try {
                            if (isEditing) {
                              await ApiService.putData(
                                '/production/${record['id']}',
                                data,
                              );
                            } else {
                              await ApiService.postData(
                                '/production',
                                data,
                              );
                            }

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);

                            if (!mounted) return;

                            setState(() {
                              _loadRecords();
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: eggGreen,
                                content: Text(
                                  isEditing
                                      ? 'Egg production updated successfully!'
                                      : 'Egg production saved successfully!',
                                ),
                              ),
                            );
                          } catch (e) {
                            setDialogState(() {
                              saving = false;
                            });

                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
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
                  label: Text(isEditing ? 'Update' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    dateController.dispose();
    traysController.dispose();
    looseEggsController.dispose();
    notesController.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: eggFreshGreen),
      filled: true,
      fillColor: eggBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5ECE6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: eggFreshGreen,
          width: 1.5,
        ),
      ),
    );
  }

  Future<void> _deleteEgg(Map<String, dynamic> record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Delete Egg Production'),
          content: const Text(
            'Are you sure you want to delete this egg production record?',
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
      await ApiService.deleteData('/production/${record['id']}');
      await _refreshRecords();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: eggGreen,
          content: Text('Egg production deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete: $e')),
      );
    }
  }

  Widget _productionRecord(Map<String, dynamic> record) {
    final trays = _number(record['trays_collected']);
    final loose = _number(record['loose_eggs']);
    final estimatedEggs = (trays * 30) + loose;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEE8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5DF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(
                  child: Text('🥚', style: TextStyle(fontSize: 25)),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['production_date']?.toString() ?? 'No date',
                      style: const TextStyle(
                        color: eggDarkText,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Production record',
                      style: TextStyle(
                        color: eggMutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _showEggDialog(record: record),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: eggFreshGreen,
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () => _deleteEgg(record),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const Divider(height: 25, color: Color(0xFFEFF2EF)),
          Row(
            children: [
              Expanded(
                child: _recordValue(
                  'Trays',
                  trays.toString(),
                  Icons.inventory_2_outlined,
                ),
              ),
              Expanded(
                child: _recordValue(
                  'Loose Eggs',
                  loose.toString(),
                  Icons.egg_alt_outlined,
                ),
              ),
              Expanded(
                child: _recordValue(
                  'Estimated Eggs',
                  estimatedEggs.toString(),
                  Icons.analytics_outlined,
                ),
              ),
            ],
          ),
          if ((record['notes'] ?? '').toString().trim().isNotEmpty) ...[
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: eggBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Notes: ${record['notes']}',
                style: const TextStyle(
                  color: eggMutedText,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _recordValue(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: eggFreshGreen),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: eggMutedText,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: eggDarkText,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim().toLowerCase();
              });
            },
            decoration: InputDecoration(
              hintText: 'Search date or notes...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: eggFreshGreen,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE8EEE8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE8EEE8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: eggFreshGreen,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: _pickFilterDate,
          icon: const Icon(Icons.calendar_month_rounded),
          label: Text(
            _selectedDate == null
                ? 'Filter by date'
                : _selectedDate!.toIso8601String().split('T')[0],
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: eggGreen,
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
            side: const BorderSide(color: Color(0xFFDCE7DE)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (_selectedDate != null || _searchQuery.isNotEmpty)
          TextButton.icon(
            onPressed: () {
              setState(() {
                _selectedDate = null;
                _searchQuery = '';
                _searchController.clear();
              });
            },
            icon: const Icon(Icons.clear_rounded),
            label: const Text('Clear filters'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.redAccent,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: eggBackground,
      body: FutureBuilder<dynamic>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          final waiting =
              snapshot.connectionState == ConnectionState.waiting;

          final List<dynamic> records =
              snapshot.hasData && snapshot.data is List
                  ? snapshot.data as List<dynamic>
                  : [];

          final filteredRecords = _filterRecords(records);

          return RefreshIndicator(
            color: eggFreshGreen,
            onRefresh: _refreshRecords,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Egg Production',
                                    style: TextStyle(
                                      color: eggDarkText,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Manage and monitor your daily egg collection.',
                                    style: TextStyle(
                                      color: eggMutedText,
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
                                color: eggGreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              onPressed: () => _showEggDialog(),
                              style: FilledButton.styleFrom(
                                backgroundColor: eggGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 17,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 19),
                              label: const Text('Add Production'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _buildFilters(),
                        const SizedBox(height: 25),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Production History',
                                style: TextStyle(
                                  color: eggDarkText,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${filteredRecords.length} records',
                              style: const TextStyle(
                                color: eggMutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
                if (snapshot.hasError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.red,
                            size: 45,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Unable to load egg production records.',
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _refreshRecords,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (waiting)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: eggFreshGreen,
                      ),
                    ),
                  )
                else if (filteredRecords.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🥚', style: TextStyle(fontSize: 55)),
                          const SizedBox(height: 12),
                          Text(
                            records.isEmpty
                                ? 'No egg production records yet.'
                                : 'No matching records found.',
                            style: const TextStyle(
                              color: eggMutedText,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            records.isEmpty
                                ? 'Click Add Production to get started.'
                                : 'Try changing or clearing your filters.',
                            style: const TextStyle(
                              color: eggMutedText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(26, 0, 26, 28),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final record = Map<String, dynamic>.from(
                            filteredRecords[index] as Map,
                          );

                          return _productionRecord(record);
                        },
                        childCount: filteredRecords.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../models/eco_activity.dart';
import '../../services/activity_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/eco_widgets.dart';

class AddEditActivityScreen extends StatefulWidget {
  final EcoActivity? activity;
  const AddEditActivityScreen({super.key, this.activity});

  @override
  State<AddEditActivityScreen> createState() => _AddEditActivityScreenState();
}

class _AddEditActivityScreenState extends State<AddEditActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  ActivityType _selectedType = ActivityType.carbon;
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;
  final _activityService = ActivityService();

  bool get _isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final a = widget.activity!;
      _titleCtrl.text = a.title;
      _amountCtrl.text = a.amount.toString();
      _unitCtrl.text = a.unit;
      _noteCtrl.text = a.note;
      _selectedType = a.type;
      _selectedDate = a.date;
    } else {
      _unitCtrl.text = 'kg CO₂';
    }
  }

  void _onTypeChanged(ActivityType type) {
    setState(() {
      _selectedType = type;
      switch (type) {
        case ActivityType.carbon:
          _unitCtrl.text = 'kg CO₂';
          break;
        case ActivityType.energy:
          _unitCtrl.text = 'kWh';
          break;
        case ActivityType.waste:
          _unitCtrl.text = 'kg';
          break;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final activity = EcoActivity(
        id: widget.activity?.id,
        userId: uid,
        type: _selectedType,
        title: _titleCtrl.text.trim(),
        amount: double.parse(_amountCtrl.text),
        unit: _unitCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
        date: _selectedDate,
      );

      if (_isEditing) {
        await _activityService.updateActivity(activity);
      } else {
        await _activityService.addActivity(activity);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditing ? 'Activity updated!' : 'Activity added!'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _unitCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Activity' : 'Add Activity'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? size.width * 0.15 : 20,
          vertical: 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Activity Type Selector
              const Text(
                'Activity Type',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark),
              ),
              const SizedBox(height: 10),
              Row(
                children: ActivityType.values.map((type) {
                  final isSelected = _selectedType == type;
                  String label;
                  Color color;
                  IconData icon;
                  switch (type) {
                    case ActivityType.carbon:
                      label = 'Carbon';
                      color = AppTheme.carbonColor;
                      icon = Icons.cloud_outlined;
                      break;
                    case ActivityType.energy:
                      label = 'Energy';
                      color = AppTheme.energyColor;
                      icon = Icons.bolt_outlined;
                      break;
                    case ActivityType.waste:
                      label = 'Waste';
                      color = AppTheme.wasteColor;
                      icon = Icons.delete_outline;
                      break;
                  }
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _onTypeChanged(type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.15)
                              : Colors.white,
                          border: Border.all(
                            color: isSelected ? color : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Icon(icon,
                                color: isSelected ? color : Colors.grey,
                                size: 22),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isSelected ? color : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              EcoTextField(
                label: 'Activity Title',
                hint: 'e.g. Car commute to office',
                controller: _titleCtrl,
                prefixIcon: Icons.title_rounded,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),

              // Amount + Unit Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: EcoTextField(
                      label: 'Amount',
                      hint: '0.0',
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      prefixIcon: Icons.numbers_rounded,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: EcoTextField(
                      label: 'Unit',
                      hint: 'kg CO₂',
                      controller: _unitCtrl,
                      prefixIcon: Icons.straighten_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Date Picker
              const Text(
                'Date',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppTheme.primaryGreen),
                      const SizedBox(width: 10),
                      Text(
                        DateFormat('dd MMM, yyyy').format(_selectedDate),
                        style: const TextStyle(fontSize: 14),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down,
                          color: AppTheme.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              EcoTextField(
                label: 'Note (optional)',
                hint: 'Any additional details...',
                controller: _noteCtrl,
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 28),

              EcoButton(
                label: _isEditing ? 'Update Activity' : 'Save Activity',
                onPressed: _save,
                isLoading: _loading,
                icon: _isEditing ? Icons.update_rounded : Icons.save_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

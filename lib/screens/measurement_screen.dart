import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/growth_calculator.dart';
import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/disclaimer_card.dart';
import 'result_screen.dart';

class MeasurementScreen extends StatefulWidget {
  const MeasurementScreen({super.key});

  @override
  State<MeasurementScreen> createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentNameController = TextEditingController();
  final _childNameController = TextEditingController();
  final _valueController = TextEditingController();

  Sex? _sex;
  DateTime? _dob;
  DateTime _measurementDate = DateTime.now();
  MeasurementPosition? _position;
  String? _error;

  static final _dateFormat = DateFormat('d MMMM yyyy');

  @override
  void initState() {
    super.initState();
    _loadRegisteredParentName();
  }

  Future<void> _loadRegisteredParentName() async {
    final preferences = await SharedPreferences.getInstance();
    final parentName = preferences.getString('user_name');
    if (!mounted || parentName == null || parentName.trim().isEmpty) return;
    setState(() => _parentNameController.text = parentName);
  }

  bool get _recommendLying {
    if (_dob == null) return true;
    final days = _measurementDate.difference(_dob!).inDays;
    return days < 731;
  }

  Future<void> _pickDate({required bool isDob}) async {
    final now = DateTime.now();
    final initial = isDob ? (_dob ?? DateTime(now.year - 1)) : _measurementDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 6),
      lastDate: now,
      helpText: isDob ? "Child's date of birth" : 'Measurement date',
    );
    if (picked == null) return;
    setState(() {
      if (isDob) {
        _dob = picked;
      } else {
        _measurementDate = picked;
      }
      // Reset an explicit position choice if it no longer matches the
      // recommended posture for the newly-selected dates, so we never
      // silently apply a correction the user didn't confirm.
      _position = null;
    });
  }

  void _submit() {
    setState(() => _error = null);

    if (_sex == null) {
      setState(() => _error = "Please select the child's sex.");
      return;
    }
    if (_dob == null) {
      setState(() => _error = "Please enter the child's date of birth.");
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final value = double.tryParse(_valueController.text.trim());
    if (value == null) {
      setState(() => _error = 'Please enter a valid measurement.');
      return;
    }

    final position = _position ??
        (_recommendLying
            ? MeasurementPosition.lying
            : MeasurementPosition.standing);

    try {
      final result = GrowthCalculator.calculate(
        sex: _sex!,
        dateOfBirth: _dob!,
        measurementDate: _measurementDate,
        measuredValueCm: value,
        position: position,
      );
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
      );
    } on AgeOutOfRangeException catch (e) {
      setState(() => _error = e.message);
    } on InvalidDatesException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  void dispose() {
    _parentNameController.dispose();
    _childNameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('New screening'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DisclaimerCard(compact: true),
                  const SizedBox(height: 24),
                  _SectionLabel('Parent / caregiver name'),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _parentNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Enter the parent or caregiver name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter the parent or caregiver name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel("Child's name"),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _childNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: "Enter the child's name",
                      prefixIcon: Icon(Icons.child_care_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Enter the child's name";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel("Child's sex"),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SelectableChip(
                          label: 'Girl',
                          icon: Icons.female_rounded,
                          selected: _sex == Sex.female,
                          onTap: () => setState(() => _sex = Sex.female),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SelectableChip(
                          label: 'Boy',
                          icon: Icons.male_rounded,
                          selected: _sex == Sex.male,
                          onTap: () => setState(() => _sex = Sex.male),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _SectionLabel('Date of birth'),
                  const SizedBox(height: 10),
                  _DateField(
                    value: _dob,
                    placeholder: 'Select date of birth',
                    format: _dateFormat,
                    onTap: () => _pickDate(isDob: true),
                  ),
                  const SizedBox(height: 26),
                  _SectionLabel('Measurement date'),
                  const SizedBox(height: 10),
                  _DateField(
                    value: _measurementDate,
                    placeholder: 'Select measurement date',
                    format: _dateFormat,
                    onTap: () => _pickDate(isDob: false),
                  ),
                  const SizedBox(height: 26),
                  _SectionLabel('Length or height (cm)'),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _valueController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d{0,3}\.?\d{0,1}')),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'e.g. 74.5',
                      suffixText: 'cm',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty)
                        return 'Enter the measured value';
                      final n = double.tryParse(v.trim());
                      if (n == null) return 'Enter a valid number';
                      if (n < 30 || n > 130)
                        return 'Enter a value between 30 and 130 cm';
                      return null;
                    },
                  ),
                  const SizedBox(height: 26),
                  _SectionLabel('How was the child measured?'),
                  const SizedBox(height: 4),
                  Text(
                    _recommendLying
                        ? 'Recommended for this age: lying down (recumbent length).'
                        : 'Recommended for this age: standing (height).',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SelectableChip(
                          label: 'Lying down',
                          icon: Icons.airline_seat_flat_rounded,
                          selected: (_position ??
                                  (_recommendLying
                                      ? MeasurementPosition.lying
                                      : MeasurementPosition.standing)) ==
                              MeasurementPosition.lying,
                          onTap: () => setState(
                              () => _position = MeasurementPosition.lying),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SelectableChip(
                          label: 'Standing',
                          icon: Icons.accessibility_new_rounded,
                          selected: (_position ??
                                  (_recommendLying
                                      ? MeasurementPosition.lying
                                      : MeasurementPosition.standing)) ==
                              MeasurementPosition.standing,
                          onTap: () => setState(
                              () => _position = MeasurementPosition.standing),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.severelyStuntedBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.severelyStunted, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(
                                  color: AppColors.severelyStunted,
                                  fontSize: 13.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.insights_rounded),
                    label: const Text('Calculate Z-score'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime? value;
  final String placeholder;
  final DateFormat format;
  final VoidCallback onTap;

  const _DateField({
    required this.value,
    required this.placeholder,
    required this.format,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(
              value == null ? placeholder : format.format(value!),
              style: TextStyle(
                fontSize: 15,
                color: value == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SelectableChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentLight : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 1.6 : 1),
        ),
        child: Column(
          children: [
            Icon(icon,
                color:
                    selected ? AppColors.accentDark : AppColors.textSecondary,
                size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color:
                    selected ? AppColors.accentDark : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

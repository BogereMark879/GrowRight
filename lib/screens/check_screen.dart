import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../logic/growth_calculator.dart';
import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/child_figure.dart';
import '../widgets/common.dart';
import '../widgets/disclaimer_card.dart';
import 'result_screen.dart';

/// Data-entry form. Only what the WHO calculation needs is asked for —
/// no names, photos, contact details or location — and nothing entered
/// here is ever written to storage or sent anywhere.
class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  final _scrollController = ScrollController();

  Sex? _sex;
  DateTime? _dob;
  DateTime _measurementDate = _today();
  MeasurementPosition? _chosenPosition;
  String? _error;

  static final _dateFormat = DateFormat('d MMM yyyy');

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int? get _ageInDays =>
      _dob == null ? null : GrowthCalculator.ageInDays(_dob!, _measurementDate);

  bool get _recommendLying =>
      _ageInDays == null || GrowthCalculator.usesLengthStandard(_ageInDays!);

  MeasurementPosition get _recommendedPosition => _recommendLying
      ? MeasurementPosition.lying
      : MeasurementPosition.standing;

  MeasurementPosition get _position => _chosenPosition ?? _recommendedPosition;

  Future<void> _pickDate({required bool isDob}) async {
    final today = _today();
    final earliest = DateTime(today.year - 6, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: isDob
          ? (_dob ?? DateTime(today.year - 1, today.month, today.day))
          : _measurementDate,
      firstDate: isDob ? earliest : (_dob ?? earliest),
      lastDate: today,
      helpText: isDob ? "CHILD'S DATE OF BIRTH" : 'DATE OF MEASUREMENT',
      fieldHintText: 'dd/mm/yyyy',
    );
    if (picked == null) return;
    setState(() {
      _error = null;
      if (isDob) {
        _dob = picked;
        if (_measurementDate.isBefore(picked)) _measurementDate = picked;
      } else {
        _measurementDate = picked;
      }
      // The recommended posture may change with age; drop an explicit
      // choice so a 0.7 cm correction is never applied unconfirmed.
      _chosenPosition = null;
    });
  }

  void _showError(String message) {
    setState(() => _error = message);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (_sex == null)
      return _showError('Please choose: is the child a girl or a boy?');
    if (_dob == null) {
      return _showError('Please choose the date the child was born.');
    }
    if (!_formKey.currentState!.validate()) return;

    final value = _parse(_valueController.text)!;
    try {
      final result = GrowthCalculator.calculate(
        sex: _sex!,
        dateOfBirth: _dob!,
        measurementDate: _measurementDate,
        measuredValueCm: value,
        position: _position,
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: result, onNewCheck: _reset),
        ),
      );
    } on AgeOutOfRangeException catch (e) {
      _showError(e.message);
    } on InvalidDatesException catch (e) {
      _showError(e.message);
    } on ImplausibleMeasurementException catch (e) {
      _showError(e.message);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _valueController.clear();
    setState(() {
      _sex = null;
      _dob = null;
      _measurementDate = _today();
      _chosenPosition = null;
      _error = null;
    });
  }

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    _valueController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final age = _ageInDays;
    final hasInput =
        _sex != null || _dob != null || _valueController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const BrandTitle(
          'Check your child',
          leadingAsset: BrandAssets.appIcon,
        ),
        actions: [
          if (hasInput)
            TextButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded, size: 20),
              label: const Text('Clear'),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              PageHero(
                title: 'Is your child growing well?',
                text: 'Answer 4 easy questions.',
                picture: ChildFigure(sex: _sex ?? Sex.female, size: 92),
              ),
              const SizedBox(height: 22),
              _Step(
                number: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionLabel('Is the child a boy or a girl',
                        helper: 'Girls and boys grow differently'),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceTile(
                            label: 'Girl',
                            icon: Icons.female_rounded,
                            selected: _sex == Sex.female,
                            onTap: () => setState(() {
                              _sex = Sex.female;
                              _error = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceTile(
                            label: 'Boy',
                            icon: Icons.male_rounded,
                            selected: _sex == Sex.male,
                            onTap: () => setState(() {
                              _sex = Sex.male;
                              _error = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _Step(
                number: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionLabel('When was the child born?',
                        helper:
                            'Look at the child health card if you are not sure.'),
                    _DateField(
                      label: 'Date of birth',
                      value: _dob,
                      placeholder: 'Tap to choose the date',
                      format: _dateFormat,
                      icon: Icons.cake_outlined,
                      onTap: () => _pickDate(isDob: true),
                    ),
                    const SizedBox(height: 12),
                    _DateField(
                      label: 'Date of measurement',
                      value: _measurementDate,
                      placeholder: 'Tap to choose the date',
                      format: _dateFormat,
                      icon: Icons.event_outlined,
                      onTap: () => _pickDate(isDob: false),
                    ),
                    if (age != null) ...[
                      const SizedBox(height: 12),
                      _AgeChip(ageInDays: age),
                    ],
                  ],
                ),
              ),
              _Step(
                number: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel(
                      _recommendLying
                          ? 'How long is the child? (in cm)'
                          : 'How tall is the child? (in cm)',
                      helper: 'Write the number from the measuring board, '
                          'for example 74.5',
                    ),
                    TextFormField(
                      controller: _valueController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      onChanged: (_) => setState(() {}),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d{0,3}([.,]\d?)?')),
                      ],
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        hintText: '0.0',
                        suffixText: 'cm',
                        prefixIcon: Icon(Icons.straighten_rounded),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please write how tall the child is';
                        }
                        final n = _parse(v);
                        if (n == null)
                          return 'Please write a number, e.g. 74.5';
                        if (n < 38 || n > 130) {
                          return 'Enter a value between 38 and 130 cm';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              _Step(
                number: 4,
                isLast: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel(
                      'Was the child lying down or standing?',
                      helper: _recommendLying
                          ? 'Children under 2 years should be measured lying down.'
                          : 'Children 2 years and older should be measured standing.',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceTile(
                            label: 'Lying down',
                            caption: 'Length',
                            icon: Icons.airline_seat_flat_rounded,
                            selected: _position == MeasurementPosition.lying,
                            onTap: () => setState(() =>
                                _chosenPosition = MeasurementPosition.lying),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceTile(
                            label: 'Standing',
                            caption: 'Height',
                            icon: Icons.accessibility_new_rounded,
                            selected: _position == MeasurementPosition.standing,
                            onTap: () => setState(() =>
                                _chosenPosition = MeasurementPosition.standing),
                          ),
                        ),
                      ],
                    ),
                    if (_position != _recommendedPosition) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        icon: Icons.tune_rounded,
                        text: _recommendLying
                            ? 'No problem — the app will add 0.7 cm, because '
                                'children measure a little shorter standing up.'
                            : 'No problem — the app will take away 0.7 cm, '
                                'because children measure a little longer lying down.',
                      ),
                    ],
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                InfoBanner(
                  icon: Icons.error_outline_rounded,
                  text: _error!,
                  color: AppColors.severelyStunted,
                  background: AppColors.severelyStuntedBg,
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('See the result'),
              ),
              const SizedBox(height: 18),
              const DisclaimerCard(compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Numbered step with a connecting rail, so the form reads as a short,
/// guided sequence rather than a wall of fields.
class _Step extends StatelessWidget {
  final int number;
  final Widget child;
  final bool isLast;
  const _Step({required this.number, required this.child, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF2F9A5A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text('$number',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 24),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final String placeholder;
  final DateFormat format;
  final IconData icon;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.format,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(icon),
              suffixIcon: const Icon(Icons.expand_more_rounded),
            ),
            child: Text(
              value == null ? placeholder : format.format(value!),
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
                color: value == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeChip extends StatelessWidget {
  final int ageInDays;
  const _AgeChip({required this.ageInDays});

  @override
  Widget build(BuildContext context) {
    final outOfRange = ageInDays < 0 || ageInDays > GrowthCalculator.maxAgeDays;
    final ageInMonths =
        (ageInDays / GrowthCalculator.daysPerMonth).toStringAsFixed(2);
    final color =
        outOfRange ? AppColors.severelyStunted : AppColors.primaryDark;
    final bg =
        outOfRange ? AppColors.severelyStuntedBg : AppColors.primaryLight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(outOfRange ? Icons.error_outline_rounded : Icons.child_care,
              size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              outOfRange
                  ? 'Age $ageInMonths months — this app is only for children up to 5 years.'
                  : 'Your child\'s age: $ageInMonths months',
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

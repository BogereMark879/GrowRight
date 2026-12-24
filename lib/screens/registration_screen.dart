import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../api_config.dart';
import '../theme/app_theme.dart';
import 'measurement_screen.dart';

typedef RegistrationRequest = Future<http.Response> Function(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
});

Future<http.Response> _sendRegistrationRequest(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
}) {
  return http
      .post(uri, headers: headers, body: body)
      .timeout(const Duration(seconds: 10));
}

RegistrationRequest registrationRequest = _sendRegistrationRequest;

enum RegistrationRole { parent, vht }

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _villageController = TextEditingController();
  final _subcountyController = TextEditingController();
  final _districtController = TextEditingController();
  RegistrationRole _role = RegistrationRole.parent;
  bool _saving = false;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final response = await registrationRequest(
        Uri.parse(ApiConfig.registerUserUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'role': _role.name,
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'village': _villageController.text.trim(),
          'subcounty': _subcountyController.text.trim(),
          'district': _districtController.text.trim(),
        }),
      );

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(body['error'] ?? 'The profile could not be saved.');
      }

      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('is_registered', true);
      await preferences.setInt('user_id', body['user_id'] as int);
      await preferences.setString('user_role', _role.name);
      await preferences.setString('user_name', _nameController.text.trim());
      await preferences.setString('user_phone', _phoneController.text.trim());
      await preferences.setString(
          'user_village', _villageController.text.trim());
      await preferences.setString(
          'user_subcounty', _subcountyController.text.trim());
      await preferences.setString(
          'user_district', _districtController.text.trim());

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MeasurementScreen()),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _villageController.dispose();
    _subcountyController.dispose();
    _districtController.dispose();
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
        title: const Text('Create your profile'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Before the first screening',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  'A few details help us understand who is using GrowRight and support safer follow-up. Your information stays on this device.',
                  style:
                      TextStyle(color: AppColors.textSecondary, height: 1.45),
                ),
                const SizedBox(height: 24),
                const _SectionLabel('I am registering as'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _RoleChoice(
                        label: 'Parent / caregiver',
                        icon: Icons.family_restroom_rounded,
                        selected: _role == RegistrationRole.parent,
                        onTap: () =>
                            setState(() => _role = RegistrationRole.parent),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleChoice(
                        label: 'Health worker (VHT)',
                        icon: Icons.health_and_safety_rounded,
                        selected: _role == RegistrationRole.vht,
                        onTap: () =>
                            setState(() => _role = RegistrationRole.vht),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _field(
                  controller: _nameController,
                  label: _role == RegistrationRole.parent
                      ? 'Parent / caregiver name'
                      : 'Health worker name',
                  icon: Icons.person_outline_rounded,
                  validator: (value) => _required(value, 'Enter your name'),
                ),
                const SizedBox(height: 16),
                _field(
                  controller: _phoneController,
                  label: 'Telephone contact',
                  hint: 'e.g. 07XXXXXXXX',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 +()-]'))
                  ],
                  validator: (value) {
                    final required =
                        _required(value, 'Enter a telephone contact');
                    if (required != null) return required;
                    if (value!.replaceAll(RegExp(r'\D'), '').length < 9) {
                      return 'Enter a valid telephone contact';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _field(
                  controller: _villageController,
                  label: 'Village',
                  hint: 'Where does the child live or you provide care?',
                  icon: Icons.location_on_outlined,
                  validator: (value) => _required(value, 'Enter your village'),
                ),
                const SizedBox(height: 16),
                _field(
                  controller: _subcountyController,
                  label: 'Subcounty',
                  icon: Icons.map_outlined,
                  validator: (value) =>
                      _required(value, 'Enter your subcounty'),
                ),
                const SizedBox(height: 16),
                _field(
                  controller: _districtController,
                  label: 'District',
                  icon: Icons.location_city_outlined,
                  validator: (value) => _required(value, 'Enter your district'),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.privacy_tip_outlined,
                          color: AppColors.primaryDark, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Do not enter a child\'s name or other sensitive medical information here. Child-specific details are captured in each screening.',
                          style: TextStyle(
                              color: AppColors.primaryDark,
                              height: 1.4,
                              fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                if (_error != null) ...[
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
                            child: Text(_error!,
                                style: const TextStyle(
                                    color: AppColors.severelyStunted))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                ElevatedButton(
                  onPressed: _saving ? null : _register,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Continue to screening'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value, String message) {
    return value == null || value.trim().isEmpty ? message : null;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
          labelText: label, hintText: hint, prefixIcon: Icon(icon)),
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: TextCapitalization.words,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary));
  }
}

class _RoleChoice extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChoice(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color:
                    selected ? AppColors.primaryDark : AppColors.textSecondary),
            const SizedBox(height: 6),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

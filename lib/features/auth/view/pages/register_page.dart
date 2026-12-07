import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/view/widgets/pg_form_fields.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_event.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/view/widgets/loading_overlay.dart';
import '../widgets/role_selector.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  String _selectedRole = AppConstants.roleUser;
  bool _obscurePassword = true;

  // Common auth fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // User-specific controllers
  final _userNameController = TextEditingController();
  final _userAddressController = TextEditingController();
  final _userPhoneController = TextEditingController();
  final _collegeController = TextEditingController();
  final _courseController = TextEditingController();
  final _yearOfStudyController = TextEditingController();
  final _experienceController = TextEditingController();
  final _companyController = TextEditingController();

  DateTime? _dob;
  String _userGender = 'Male';
  String _occupation = 'Studying';

  // PG Owner-specific controllers
  final _ownerNameController = TextEditingController();
  final PGFormController _pgFormController = PGFormController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _userNameController.dispose();
    _userAddressController.dispose();
    _userPhoneController.dispose();
    _collegeController.dispose();
    _courseController.dispose();
    _yearOfStudyController.dispose();
    _experienceController.dispose();
    _companyController.dispose();
    _ownerNameController.dispose();
    _pgFormController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 12, now.month, now.day),
    );
    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole == AppConstants.roleUser) {
      if (_dob == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your Date of Birth.')),
        );
        return;
      }

      final user = UserModel(
        uid: '',
        name: _userNameController.text.trim(),
        email: _emailController.text.trim(),
        role: AppConstants.roleUser,
        phone: _userPhoneController.text.trim(),
        address: _userAddressController.text.trim(),
        dob: _dob,
        gender: _userGender,
        occupation: _occupation,
        collegeName: _occupation == 'Studying'
            ? _collegeController.text.trim()
            : '',
        course: _occupation == 'Studying' ? _courseController.text.trim() : '',
        yearOfStudy: _occupation == 'Studying'
            ? _yearOfStudyController.text.trim()
            : '',
        yearsOfExperience: _occupation == 'Employee'
            ? _experienceController.text.trim()
            : '',
        companyName: _occupation == 'Employee'
            ? _companyController.text.trim()
            : '',
      );

      context.read<AuthBloc>().add(
        AuthRegisterUserEvent(user: user, password: _passwordController.text),
      );
    } else {
      final minRent = double.parse(_pgFormController.minRentController.text);
      final maxRent = double.parse(_pgFormController.maxRentController.text);
      final pgName = _pgFormController.nameController.text.trim();
      final ownerName = _ownerNameController.text.trim().isNotEmpty
          ? _ownerNameController.text.trim()
          : pgName;

      final owner = UserModel(
        uid: '',
        name: ownerName,
        email: _emailController.text.trim(),
        role: AppConstants.roleOwner,
        phone: _pgFormController.contactController.text.trim(),
        address: _pgFormController.addressController.text.trim(),
        pgName: pgName,
      );

      final initialPg = PGModel(
        id: '',
        ownerId: '',
        name: pgName,
        contactPhone: _pgFormController.contactController.text.trim(),
        ownerEmail: _emailController.text.trim(),
        address: _pgFormController.addressController.text.trim(),
        area: _pgFormController.area,
        latitude: _pgFormController.latitude,
        longitude: _pgFormController.longitude,
        description: _pgFormController.descriptionController.text.trim(),
        minRent: minRent,
        maxRent: maxRent,
        gender: _pgFormController.gender,
        sharing: _pgFormController.sharing.toList(),
        ac: _pgFormController.ac,
        food: _pgFormController.food,
        features: _pgFormController.features.toList(),
        photos: const [],
        createdAt: DateTime.now(),
      );

      context.read<AuthBloc>().add(
        AuthRegisterOwnerEvent(
          owner: owner,
          password: _passwordController.text,
          initialPg: initialPg,
          photoFiles: _pgFormController.pickedPhotos,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Create Account')),
          body: LoadingOverlay(
            isLoading: loading,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Register As',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          RoleSelector(
                            selectedRole: _selectedRole,
                            onChanged: (role) {
                              setState(() => _selectedRole = role);
                            },
                          ),
                          const SizedBox(height: 20),
                          if (_selectedRole == AppConstants.roleUser)
                            ..._buildUserFields()
                          else
                            ..._buildOwnerFields(),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: _selectedRole == AppConstants.roleOwner
                                  ? 'Owner Email *'
                                  : 'Email *',
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: AppValidators.email,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Password (min 6 chars) *',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                              ),
                            ),
                            validator: AppValidators.password,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscurePassword,
                            decoration: const InputDecoration(
                              labelText: 'Confirm Password *',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Confirm your password';
                              }
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: loading ? null : _submit,
                            child: Text(
                              _selectedRole == AppConstants.roleOwner
                                  ? 'Register PG Owner & List PG'
                                  : 'Create User Account',
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildUserFields() {
    final dobText = _dob == null
        ? 'Select Date of Birth *'
        : DateFormat('dd MMM yyyy').format(_dob!);

    return [
      TextFormField(
        controller: _userNameController,
        decoration: const InputDecoration(
          labelText: 'Full Name *',
          prefixIcon: Icon(Icons.person_outline),
        ),
        validator: (v) => AppValidators.requiredField(v, 'Full name'),
      ),
      const SizedBox(height: 14),
      InkWell(
        onTap: _pickDob,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Date of Birth (DOB) *',
            prefixIcon: Icon(Icons.cake_outlined),
          ),
          child: Text(
            dobText,
            style: TextStyle(
              color: _dob == null ? Colors.grey.shade600 : null,
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _userPhoneController,
        keyboardType: TextInputType.phone,
        maxLength: 10,
        decoration: const InputDecoration(
          labelText: 'Phone Number (10 digits) *',
          prefixIcon: Icon(Icons.phone_outlined),
          counterText: '',
        ),
        validator: AppValidators.phone10Digits,
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _userAddressController,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'Address *',
          prefixIcon: Icon(Icons.home_outlined),
        ),
        validator: (v) => AppValidators.requiredField(v, 'Address'),
      ),
      const SizedBox(height: 16),
      const Text('Gender *', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        children: AppConstants.userGenders.map((g) {
          return ChoiceChip(
            label: Text(g),
            selected: _userGender == g,
            onSelected: (_) => setState(() => _userGender = g),
          );
        }).toList(),
      ),
      const SizedBox(height: 14),
      const Text(
        'Occupation *',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        children: AppConstants.occupations.map((occ) {
          return ChoiceChip(
            label: Text(occ),
            selected: _occupation == occ,
            onSelected: (_) => setState(() => _occupation = occ),
          );
        }).toList(),
      ),
      const SizedBox(height: 14),
      if (_occupation == 'Studying') ...[
        TextFormField(
          controller: _collegeController,
          decoration: const InputDecoration(
            labelText: 'College / School Name *',
            prefixIcon: Icon(Icons.school_outlined),
          ),
          validator: (v) => AppValidators.requiredField(v, 'College/school'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _courseController,
          decoration: const InputDecoration(
            labelText: 'Course / Degree *',
            prefixIcon: Icon(Icons.menu_book_outlined),
          ),
          validator: (v) => AppValidators.requiredField(v, 'Course/degree'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _yearOfStudyController,
          decoration: const InputDecoration(
            labelText: 'Year of Study (e.g. 2nd Year) *',
            prefixIcon: Icon(Icons.calendar_today_outlined),
          ),
          validator: (v) => AppValidators.requiredField(v, 'Year of study'),
        ),
      ] else ...[
        TextFormField(
          controller: _companyController,
          decoration: const InputDecoration(
            labelText: 'Company Name *',
            prefixIcon: Icon(Icons.business_outlined),
          ),
          validator: (v) => AppValidators.requiredField(v, 'Company name'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _experienceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Years of Experience *',
            prefixIcon: Icon(Icons.work_outline),
          ),
          validator: (v) =>
              AppValidators.requiredField(v, 'Years of experience'),
        ),
      ],
    ];
  }

  List<Widget> _buildOwnerFields() {
    return [
      TextFormField(
        controller: _ownerNameController,
        decoration: const InputDecoration(
          labelText: 'Owner Name (Optional)',
          prefixIcon: Icon(Icons.person_outline),
        ),
      ),
      const SizedBox(height: 14),
      PGFormFields(controller: _pgFormController),
    ];
  }
}

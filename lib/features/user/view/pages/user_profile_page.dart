import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:pg_app/core/constants/app_constants.dart';
import 'package:pg_app/core/services/notifications/notification_service.dart';
import 'package:pg_app/core/utils/validators.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_event.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/features/user/viewmodel/profile/user_profile_bloc.dart';
import 'package:pg_app/features/user/viewmodel/profile/user_profile_event.dart';
import 'package:pg_app/features/user/viewmodel/profile/user_profile_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/view/widgets/loading_overlay.dart';
import 'package:pg_app/shared/viewmodel/theme_cubit.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final uid = auth is Authenticated ? auth.uid : '';

    return BlocProvider(
      create: (ctx) =>
          UserProfileBloc(ctx.read<PGRepository>())
            ..add(UserProfileLoaded(uid)),
      child: _UserProfileView(uid: uid),
    );
  }
}

class _UserProfileView extends StatefulWidget {
  final String uid;

  const _UserProfileView({required this.uid});

  @override
  State<_UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<_UserProfileView> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _collegeController = TextEditingController();
  final _courseController = TextEditingController();
  final _yearController = TextEditingController();
  final _companyController = TextEditingController();
  final _experienceController = TextEditingController();

  DateTime? _dob;
  String _gender = 'Male';
  String _occupation = 'Studying';
  String _email = '';
  bool _hydrated = false;
  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _collegeController.dispose();
    _courseController.dispose();
    _yearController.dispose();
    _companyController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _populate(UserModel user, {bool force = false}) {
    if (_hydrated && !force) return;
    _hydrated = true;
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    _addressController.text = user.address;
    _collegeController.text = user.collegeName;
    _courseController.text = user.course;
    _yearController.text = user.yearOfStudy;
    _companyController.text = user.companyName;
    _experienceController.text = user.yearsOfExperience;
    _dob = user.dob;
    _gender = AppConstants.userGenders.contains(user.gender)
        ? user.gender
        : 'Male';
    _occupation = AppConstants.occupations.contains(user.occupation)
        ? user.occupation
        : 'Studying';
    _email = user.email;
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

  void _saveProfile() {
    if (!_formKey.currentState!.validate() || widget.uid.isEmpty) return;

    context.read<UserProfileBloc>().add(
      UserProfileUpdateRequested(
        uid: widget.uid,
        data: {
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
          'dob': _dob,
          'gender': _gender,
          'occupation': _occupation,
          'collegeName': _occupation == 'Studying'
              ? _collegeController.text.trim()
              : '',
          'course': _occupation == 'Studying'
              ? _courseController.text.trim()
              : '',
          'yearOfStudy': _occupation == 'Studying'
              ? _yearController.text.trim()
              : '',
          'companyName': _occupation == 'Employee'
              ? _companyController.text.trim()
              : '',
          'yearsOfExperience': _occupation == 'Employee'
              ? _experienceController.text.trim()
              : '',
        },
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<AuthBloc>().add(AuthLogoutEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();

    return BlocConsumer<UserProfileBloc, UserProfileState>(
      listener: (context, state) {
        if (state.user != null) {
          _populate(state.user!, force: state.status == ProfileStatus.saved);
        }
        if (state.status == ProfileStatus.saved) {
          setState(() => _isEditing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
        } else if (state.status == ProfileStatus.error && state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
        }
      },
      builder: (context, state) {
        if (state.status == ProfileStatus.initial ||
            state.status == ProfileStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.user != null) {
          _populate(state.user!);
        }

        final saving = state.status == ProfileStatus.saving;
        final user = state.user;

        return Scaffold(
          appBar: AppBar(title: const Text('My Profile')),
          body: LoadingOverlay(
            isLoading: saving,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: const Icon(
                            Icons.person,
                            size: 46,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Chip(
                          label: Text(
                            'USER ACCOUNT',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isEditing)
                    ..._buildReadOnlyDetails(user)
                  else
                    _buildEditForm(user, saving),
                  const SizedBox(height: 16),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Switch between light and dark theme'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    value: themeCubit.isDark,
                    onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Test Daily 8:00 AM Quote Notification'),
                    subtitle: const Text(
                      'Preview today\'s quote notification now',
                    ),
                    onTap: () async {
                      await NotificationService.instance.showDailyQuoteNow();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Daily quote notification triggered!',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildReadOnlyDetails(UserModel? user) {
    final dobStr = user?.dob != null
        ? DateFormat('dd MMM yyyy').format(user!.dob!)
        : 'Not provided';
    final occ = user?.occupation ?? _occupation;

    return [
      Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            _detailTile(Icons.person_outline, 'Full Name', user?.name ?? ''),
            const Divider(height: 1),
            _detailTile(Icons.email_outlined, 'Email', user?.email ?? _email),
            const Divider(height: 1),
            _detailTile(Icons.cake_outlined, 'Date of Birth (DOB)', dobStr),
            const Divider(height: 1),
            _detailTile(
              Icons.phone_outlined,
              'Phone Number',
              user?.phone ?? '',
            ),
            const Divider(height: 1),
            _detailTile(Icons.home_outlined, 'Address', user?.address ?? ''),
            const Divider(height: 1),
            _detailTile(Icons.wc_outlined, 'Gender', user?.gender ?? _gender),
            const Divider(height: 1),
            _detailTile(Icons.badge_outlined, 'Occupation', occ),
            if (occ == 'Studying') ...[
              const Divider(height: 1),
              _detailTile(
                Icons.school_outlined,
                'College / School',
                user?.collegeName ?? '',
              ),
              const Divider(height: 1),
              _detailTile(
                Icons.menu_book_outlined,
                'Course / Degree',
                user?.course ?? '',
              ),
              const Divider(height: 1),
              _detailTile(
                Icons.calendar_today_outlined,
                'Year of Study',
                user?.yearOfStudy ?? '',
              ),
            ] else ...[
              const Divider(height: 1),
              _detailTile(
                Icons.business_outlined,
                'Company Name',
                user?.companyName ?? '',
              ),
              const Divider(height: 1),
              _detailTile(
                Icons.work_outline,
                'Years of Experience',
                user?.yearsOfExperience ?? '',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      ElevatedButton.icon(
        onPressed: () => setState(() => _isEditing = true),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Edit Profile'),
      ),
    ];
  }

  Widget _detailTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12.5, color: Colors.grey),
      ),
      subtitle: Text(
        value.trim().isEmpty ? 'Not provided' : value,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildEditForm(UserModel? user, bool saving) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => AppValidators.requiredField(v, 'Full name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            readOnly: true,
            initialValue: _email,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDob,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date of Birth (DOB)',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
              child: Text(
                _dob == null
                    ? 'Select Date of Birth'
                    : DateFormat('dd MMM yyyy').format(_dob!),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Phone Number (10 digits) *',
              prefixIcon: Icon(Icons.phone_outlined),
              counterText: '',
            ),
            validator: AppValidators.phone10Digits,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Address *',
              prefixIcon: Icon(Icons.home_outlined),
            ),
            validator: (v) => AppValidators.requiredField(v, 'Address'),
          ),
          const SizedBox(height: 14),
          const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: AppConstants.userGenders.map((g) {
              return ChoiceChip(
                label: Text(g),
                selected: _gender == g,
                onSelected: (_) => setState(() => _gender = g),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Text(
            'Occupation',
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
          const SizedBox(height: 12),
          if (_occupation == 'Studying') ...[
            TextFormField(
              controller: _collegeController,
              decoration: const InputDecoration(
                labelText: 'College / School Name *',
                prefixIcon: Icon(Icons.school_outlined),
              ),
              validator: (v) =>
                  AppValidators.requiredField(v, 'College/school'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _courseController,
              decoration: const InputDecoration(
                labelText: 'Course / Degree *',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
              validator: (v) => AppValidators.requiredField(v, 'Course/degree'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: 'Year of Study *',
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
            const SizedBox(height: 12),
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
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: saving
                      ? null
                      : () {
                          if (user != null) _populate(user, force: true);
                          setState(() => _isEditing = false);
                        },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: saving ? null : _saveProfile,
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

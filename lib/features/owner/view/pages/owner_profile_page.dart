import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/core/services/notifications/notification_service.dart';
import 'package:pg_app/core/utils/validators.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_event.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/features/owner/viewmodel/profile/owner_profile_bloc.dart';
import 'package:pg_app/features/owner/viewmodel/profile/owner_profile_event.dart';
import 'package:pg_app/features/owner/viewmodel/profile/owner_profile_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/view/widgets/loading_overlay.dart';
import 'package:pg_app/shared/viewmodel/theme_cubit.dart';

class OwnerProfilePage extends StatelessWidget {
  const OwnerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final uid = auth is Authenticated ? auth.uid : '';

    return BlocProvider(
      create: (ctx) =>
          OwnerProfileBloc(ctx.read<PGRepository>())
            ..add(OwnerProfileLoaded(uid)),
      child: _OwnerProfileView(uid: uid),
    );
  }
}

class _OwnerProfileView extends StatefulWidget {
  final String uid;

  const _OwnerProfileView({required this.uid});

  @override
  State<_OwnerProfileView> createState() => _OwnerProfileViewState();
}

class _OwnerProfileViewState extends State<_OwnerProfileView> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _pgNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _email = '';
  bool _hydrated = false;
  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _pgNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _populate(UserModel owner, {bool force = false}) {
    if (_hydrated && !force) return;
    _hydrated = true;
    _nameController.text = owner.name;
    _pgNameController.text = owner.pgName;
    _phoneController.text = owner.phone;
    _addressController.text = owner.address;
    _email = owner.email;
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate() || widget.uid.isEmpty) return;

    context.read<OwnerProfileBloc>().add(
      OwnerProfileUpdateRequested(
        uid: widget.uid,
        data: {
          'name': _nameController.text.trim(),
          'pgName': _pgNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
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

    return BlocConsumer<OwnerProfileBloc, OwnerProfileState>(
      listener: (context, state) {
        if (state.owner != null) {
          _populate(
            state.owner!,
            force: state.status == OwnerProfileStatus.saved,
          );
        }
        if (state.status == OwnerProfileStatus.saved) {
          setState(() => _isEditing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Owner profile updated successfully')),
          );
        } else if (state.status == OwnerProfileStatus.error &&
            state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
        }
      },
      builder: (context, state) {
        if (state.status == OwnerProfileStatus.initial ||
            state.status == OwnerProfileStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.owner != null) {
          _populate(state.owner!);
        }

        final saving = state.status == OwnerProfileStatus.saving;
        final owner = state.owner;

        return Scaffold(
          appBar: AppBar(title: const Text('Owner Profile')),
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
                            Icons.apartment,
                            size: 46,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Chip(
                          label: Text(
                            'PG OWNER ACCOUNT',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isEditing)
                    ..._buildReadOnlyDetails(owner)
                  else
                    _buildEditForm(owner, saving),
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

  List<Widget> _buildReadOnlyDetails(UserModel? owner) {
    return [
      Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            _detailTile(Icons.person_outline, 'Owner Name', owner?.name ?? ''),
            const Divider(height: 1),
            _detailTile(
              Icons.apartment_outlined,
              'Primary PG Hostel Name',
              owner?.pgName ?? '',
            ),
            const Divider(height: 1),
            _detailTile(
              Icons.email_outlined,
              'Owner Email',
              owner?.email ?? _email,
            ),
            const Divider(height: 1),
            _detailTile(
              Icons.phone_outlined,
              'Contact Phone',
              owner?.phone ?? '',
            ),
            const Divider(height: 1),
            _detailTile(
              Icons.location_on_outlined,
              'PG Address',
              owner?.address ?? '',
            ),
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

  Widget _buildEditForm(UserModel? owner, bool saving) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Owner Name *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => AppValidators.requiredField(v, 'Owner name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _pgNameController,
            decoration: const InputDecoration(
              labelText: 'Primary PG Hostel Name *',
              prefixIcon: Icon(Icons.apartment_outlined),
            ),
            validator: (v) => AppValidators.requiredField(v, 'PG name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            readOnly: true,
            initialValue: _email,
            decoration: const InputDecoration(
              labelText: 'Owner Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Contact Phone (10 digits) *',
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
              labelText: 'PG Address *',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (v) => AppValidators.requiredField(v, 'Address'),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: saving
                      ? null
                      : () {
                          if (owner != null) _populate(owner, force: true);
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

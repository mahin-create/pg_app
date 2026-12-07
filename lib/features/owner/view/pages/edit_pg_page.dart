import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/loading_overlay.dart';
import 'package:pg_app/shared/view/widgets/pg_form_fields.dart';
import 'package:pg_app/features/auth/viewmodel/auth_bloc.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'package:pg_app/features/owner/viewmodel/pg_form/owner_pg_form_bloc.dart';
import 'package:pg_app/features/owner/viewmodel/pg_form/owner_pg_form_event.dart';
import 'package:pg_app/features/owner/viewmodel/pg_form/owner_pg_form_state.dart';

class EditPGPage extends StatelessWidget {
  final String pgId;
  final PGModel? initialPg;

  const EditPGPage({super.key, required this.pgId, this.initialPg});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          OwnerPGFormBloc(ctx.read<PGRepository>())
            ..add(OwnerPGLoadRequested(pgId: pgId, initialPg: initialPg)),
      child: const _EditPGView(),
    );
  }
}

class _EditPGView extends StatefulWidget {
  const _EditPGView();

  @override
  State<_EditPGView> createState() => _EditPGViewState();
}

class _EditPGViewState extends State<_EditPGView> {
  final _formKey = GlobalKey<FormState>();
  final PGFormController _controller = PGFormController();
  bool _hydrated = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _populate(PGModel pg) {
    if (_hydrated) return;
    _hydrated = true;
    _controller.nameController.text = pg.name;
    _controller.contactController.text = pg.contactPhone;
    _controller.addressController.text = pg.address;
    _controller.minRentController.text = pg.minRent.round().toString();
    _controller.maxRentController.text = pg.maxRent.round().toString();
    _controller.descriptionController.text = pg.description;
    _controller.area = pg.area;
    _controller.latitude = pg.latitude;
    _controller.longitude = pg.longitude;
    _controller.gender = pg.gender;
    _controller.sharing = pg.sharing.isNotEmpty
        ? pg.sharing.toSet()
        : {'2 Sharing'};
    _controller.ac = pg.ac;
    _controller.food = pg.food;
    _controller.features = pg.features.toSet();
    _controller.existingPhotoUrls = List<String>.from(pg.photos);
  }

  void _save(PGModel pg) {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthBloc>().state;
    final uid = auth is Authenticated ? auth.uid : pg.ownerId;
    final minRent = double.parse(_controller.minRentController.text.trim());
    final maxRent = double.parse(_controller.maxRentController.text.trim());

    context.read<OwnerPGFormBloc>().add(
      OwnerPGUpdateSubmitted(
        ownerId: uid,
        existingPg: pg,
        existingPhotoUrls: _controller.existingPhotoUrls,
        pickedPhotos: _controller.pickedPhotos,
        updatedFields: {
          'name': _controller.nameController.text.trim(),
          'contactPhone': _controller.contactController.text.trim(),
          'address': _controller.addressController.text.trim(),
          'area': _controller.area,
          'latitude': _controller.latitude,
          'longitude': _controller.longitude,
          'description': _controller.descriptionController.text.trim(),
          'minRent': minRent,
          'maxRent': maxRent,
          'rent': minRent,
          'gender': _controller.gender,
          'sharing': _controller.sharing.toList(),
          'ac': _controller.ac,
          'food': _controller.food,
          'features': _controller.features.toList(),
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PGModel pg) async {
    final bloc = context.read<OwnerPGFormBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete PG'),
        content: Text('Are you sure you want to delete "${pg.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(OwnerPGDeleteSubmitted(pg.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnerPGFormBloc, OwnerPGFormState>(
      listener: (context, state) {
        if (state.pg != null) {
          _populate(state.pg!);
        }
        if (state.status == OwnerPGFormStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PG details updated successfully')),
          );
          context.pop();
        } else if (state.status == OwnerPGFormStatus.deleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PG deleted successfully')),
          );
          context.pop();
        } else if (state.status == OwnerPGFormStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Action failed: ${state.error}')),
          );
        }
      },
      builder: (context, state) {
        if (state.status == OwnerPGFormStatus.loading ||
            state.status == OwnerPGFormStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pg = state.pg;
        if (pg == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit PG')),
            body: const Center(child: Text('PG listing not found.')),
          );
        }

        _populate(pg);
        final saving = state.status == OwnerPGFormStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit PG Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete PG',
                onPressed: saving ? null : () => _confirmDelete(context, pg),
              ),
            ],
          ),
          body: LoadingOverlay(
            isLoading: saving,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    PGFormFields(controller: _controller),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: saving ? null : () => _save(pg),
                      child: const Text('Save Changes'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

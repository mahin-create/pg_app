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

class AddPGPage extends StatelessWidget {
  const AddPGPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => OwnerPGFormBloc(ctx.read<PGRepository>()),
      child: const _AddPGView(),
    );
  }
}

class _AddPGView extends StatefulWidget {
  const _AddPGView();

  @override
  State<_AddPGView> createState() => _AddPGViewState();
}

class _AddPGViewState extends State<_AddPGView> {
  final _formKey = GlobalKey<FormState>();
  final PGFormController _controller = PGFormController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthBloc>().state;
    if (auth is! Authenticated) return;

    final pg = PGModel(
      id: '',
      ownerId: auth.uid,
      name: _controller.nameController.text.trim(),
      contactPhone: _controller.contactController.text.trim(),
      ownerEmail: '',
      address: _controller.addressController.text.trim(),
      area: _controller.area,
      latitude: _controller.latitude,
      longitude: _controller.longitude,
      description: _controller.descriptionController.text.trim(),
      minRent: double.parse(_controller.minRentController.text.trim()),
      maxRent: double.parse(_controller.maxRentController.text.trim()),
      gender: _controller.gender,
      sharing: _controller.sharing.toList(),
      ac: _controller.ac,
      food: _controller.food,
      features: _controller.features.toList(),
      photos: const [],
      createdAt: DateTime.now(),
    );

    context.read<OwnerPGFormBloc>().add(
      OwnerPGAddSubmitted(
        ownerId: auth.uid,
        pg: pg,
        pickedPhotos: _controller.pickedPhotos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New PG')),
      body: BlocConsumer<OwnerPGFormBloc, OwnerPGFormState>(
        listener: (context, state) {
          if (state.status == OwnerPGFormStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'PG "${state.pg?.name ?? ''}" added! Users will be notified.',
                ),
              ),
            );
            context.pop();
          } else if (state.status == OwnerPGFormStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to add PG: ${state.error}')),
            );
          }
        },
        builder: (context, state) {
          final saving = state.status == OwnerPGFormStatus.submitting;
          return LoadingOverlay(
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
                      onPressed: saving ? null : _submit,
                      child: const Text('Publish PG Listing'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

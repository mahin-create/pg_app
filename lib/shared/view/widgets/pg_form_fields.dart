import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:pg_app/core/constants/app_constants.dart';
import 'package:pg_app/core/services/permissions/permission_service.dart';
import 'package:pg_app/core/utils/validators.dart';
import 'map_location_picker.dart';
import 'pg_image.dart';

class PGFormController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController minRentController = TextEditingController();
  final TextEditingController maxRentController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController customFeatureController = TextEditingController();

  String area = '';
  double? latitude;
  double? longitude;
  String gender = 'Boys';
  Set<String> sharing = {'2 Sharing', '3 Sharing'};
  bool ac = false;
  bool food = true;
  Set<String> features = {'WiFi', 'Washing Machine'};
  List<String> existingPhotoUrls = [];
  List<XFile> pickedPhotos = [];

  void dispose() {
    nameController.dispose();
    contactController.dispose();
    addressController.dispose();
    minRentController.dispose();
    maxRentController.dispose();
    descriptionController.dispose();
    customFeatureController.dispose();
  }
}

class PGFormFields extends StatefulWidget {
  final PGFormController controller;

  const PGFormFields({super.key, required this.controller});

  @override
  State<PGFormFields> createState() => _PGFormFieldsState();
}

class _PGFormFieldsState extends State<PGFormFields> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMapLocation() async {
    final res = await MapLocationPickerDialog.show(
      context,
      initialLat: widget.controller.latitude,
      initialLng: widget.controller.longitude,
      initialAddress: widget.controller.addressController.text,
    );
    if (res == null || !mounted) return;
    setState(() {
      widget.controller.latitude = res.latitude;
      widget.controller.longitude = res.longitude;
      widget.controller.area = res.area;
      if (res.label.isNotEmpty) {
        widget.controller.addressController.text = res.label;
      }
    });
  }

  Future<void> _pickPhotos() async {
    try {
      final granted = await PermissionService.requestMediaPermissionForOwner();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Files / Photos permission is required to upload PG images.',
            ),
          ),
        );
        return;
      }

      final files = await _picker.pickMultiImage(
        imageQuality: 35,
        maxWidth: 600,
        maxHeight: 600,
      );
      if (files.isEmpty || !mounted) return;
      setState(() {
        final remainingSlots =
            4 -
            widget.controller.existingPhotoUrls.length -
            widget.controller.pickedPhotos.length;
        if (remainingSlots > 0) {
          widget.controller.pickedPhotos.addAll(files.take(remainingSlots));
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not pick images: $e')));
    }
  }

  void _addCustomFeature() {
    final text = widget.controller.customFeatureController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.controller.features.add(text);
      widget.controller.customFeatureController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final allFeatures = <String>{
      ...AppConstants.defaultFeatures,
      ...c.features,
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: c.nameController,
          decoration: const InputDecoration(
            labelText: 'PG Hostel Name *',
            prefixIcon: Icon(Icons.apartment),
          ),
          validator: (v) => AppValidators.requiredField(v, 'PG name'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: c.contactController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          decoration: const InputDecoration(
            labelText: 'PG Contact Number (10 digits) *',
            prefixIcon: Icon(Icons.phone),
            counterText: '',
          ),
          validator: AppValidators.phone10Digits,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: c.addressController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'PG Address & Area *',
            prefixIcon: const Icon(Icons.location_on_outlined),
            suffixIcon: IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: 'Pick on Map',
              onPressed: _pickMapLocation,
            ),
          ),
          validator: (v) => AppValidators.requiredField(v, 'PG address'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _pickMapLocation,
              icon: const Icon(Icons.pin_drop_outlined, size: 18),
              label: Text(
                c.latitude != null ? 'Map Pin Set' : 'Set Map Location',
              ),
            ),
            if (c.latitude != null && c.longitude != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${c.latitude!.toStringAsFixed(4)}, ${c.longitude!.toStringAsFixed(4)}',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: c.minRentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Min Rent (Rs.) *',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (v) => AppValidators.positiveNumber(v, 'min rent'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: c.maxRentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Max Rent (Rs.) *',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (v) {
                  final base = AppValidators.positiveNumber(v, 'max rent');
                  if (base != null) return base;
                  final minVal = double.tryParse(c.minRentController.text) ?? 0;
                  final maxVal = double.tryParse(v!.trim()) ?? 0;
                  if (maxVal < minVal) return 'Must be >= min rent';
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Gender Category *',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: AppConstants.pgGenders.map((g) {
            return ChoiceChip(
              label: Text(g),
              selected: c.gender == g,
              onSelected: (_) => setState(() => c.gender = g),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        const Text(
          'Sharing Options (Select multiple) *',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: AppConstants.sharingOptions.map((option) {
            final selected = c.sharing.contains(option);
            return FilterChip(
              label: Text(option),
              selected: selected,
              onSelected: (val) {
                setState(() {
                  if (val) {
                    c.sharing.add(option);
                  } else if (c.sharing.length > 1) {
                    c.sharing.remove(option);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('AC Room'),
                subtitle: Text(c.ac ? 'AC Available' : 'Non-AC'),
                value: c.ac,
                onChanged: (v) => setState(() => c.ac = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Food'),
                subtitle: Text(c.food ? 'With Food' : 'Without Food'),
                value: c.food,
                onChanged: (v) => setState(() => c.food = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'PG Features',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: allFeatures.map((feature) {
            final selected = c.features.contains(feature);
            return FilterChip(
              label: Text(feature),
              selected: selected,
              onSelected: (val) {
                setState(() {
                  if (val) {
                    c.features.add(feature);
                  } else {
                    c.features.remove(feature);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: c.customFeatureController,
                decoration: const InputDecoration(
                  hintText: 'Add custom feature (e.g. Lift)',
                  isDense: true,
                ),
                onSubmitted: (_) => _addCustomFeature(),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _addCustomFeature,
              child: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: c.descriptionController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Description / House Rules (Optional)',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'PG Photos (Multiple)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextButton.icon(
              onPressed: _pickPhotos,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add Photos'),
            ),
          ],
        ),
        if (c.existingPhotoUrls.isEmpty && c.pickedPhotos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: _pickPhotos,
              child: const Column(
                children: [
                  Icon(Icons.photo_library_outlined, size: 36),
                  SizedBox(height: 6),
                  Text('Tap to upload PG hostel photos'),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ...c.existingPhotoUrls.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: PGImage(
                            source: entry.value,
                            width: 110,
                            height: 110,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: InkWell(
                            onTap: () => setState(() {
                              c.existingPhotoUrls.removeAt(entry.key);
                            }),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black87,
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                ...c.pickedPhotos.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(entry.value.path),
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: InkWell(
                            onTap: () => setState(() {
                              c.pickedPhotos.removeAt(entry.key);
                            }),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black87,
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }
}

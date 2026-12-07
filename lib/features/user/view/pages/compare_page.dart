import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/view/widgets/pg_image.dart';
import 'package:pg_app/features/user/viewmodel/compare/compare_cubit.dart';

class ComparePage extends StatelessWidget {
  final List<PGModel>? initialPgs;

  const ComparePage({super.key, this.initialPgs});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompareCubit, List<PGModel>>(
      builder: (context, selectedPgs) {
        final pgs = (initialPgs != null && initialPgs!.length >= 2)
            ? initialPgs!
            : selectedPgs;

        if (pgs.length < 2) {
          return Scaffold(
            appBar: AppBar(title: const Text('Compare PGs')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.compare_arrows_rounded,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Select at least 2 PGs to compare side by side.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/user/favourites'),
                      child: const Text('Go to Favourites'),
                    ),
                    if (selectedPgs.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<CompareCubit>().clear();
                          if (context.canPop()) context.pop();
                        },
                        icon: const Icon(Icons.close),
                        label: const Text('Cancel Selected PG'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        final lowestRent = pgs
            .map((p) => p.minRent)
            .reduce((a, b) => a < b ? a : b);

        return Scaffold(
          appBar: AppBar(
            title: Text('Compare (${pgs.length} PGs)'),
            actions: [
              TextButton.icon(
                onPressed: () {
                  context.read<CompareCubit>().clear();
                  if (context.canPop()) context.pop();
                },
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
                label: const Text(
                  'Cancel All',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                dataRowMinHeight: 54,
                dataRowMaxHeight: 96,
                headingRowHeight: 120,
                columnSpacing: 18,
                border: TableBorder.all(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                columns: [
                  const DataColumn(
                    label: Text(
                      'Attribute',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pgs.map(
                    (pg) => DataColumn(
                      label: SizedBox(
                        width: 150,
                        child: Stack(
                          children: [
                            InkWell(
                              onTap: () =>
                                  context.push('/user/pg-details/${pg.id}'),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: pg.photos.isNotEmpty
                                          ? PGImage(
                                              source: pg.photos.first,
                                              width: 110,
                                              height: 62,
                                            )
                                          : Container(
                                              width: 110,
                                              height: 62,
                                              color: Colors.grey.shade300,
                                              child: const Icon(
                                                Icons.apartment,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      pg.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () =>
                                    context.read<CompareCubit>().toggle(pg),
                                borderRadius: BorderRadius.circular(12),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.black54,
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
                      ),
                    ),
                  ),
                ],
                rows: [
                  _buildRow(
                    'Rent Range',
                    pgs.map((pg) {
                      final isBest = pg.minRent == lowestRent;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              pg.rentRangeLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isBest ? Colors.green.shade700 : null,
                              ),
                            ),
                          ),
                          if (isBest)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.verified,
                                size: 15,
                                color: Colors.green,
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                  _buildRow(
                    'Gender',
                    pgs.map((pg) => Text(pg.gender)).toList(),
                  ),
                  _buildRow(
                    'Sharing',
                    pgs
                        .map(
                          (pg) => Text(
                            pg.sharing.isEmpty ? '-' : pg.sharing.join(', '),
                          ),
                        )
                        .toList(),
                  ),
                  _buildRow(
                    'Room Type',
                    pgs.map((pg) => Text(pg.ac ? 'AC' : 'Non-AC')).toList(),
                  ),
                  _buildRow(
                    'Food',
                    pgs
                        .map(
                          (pg) => Text(pg.food ? 'With Food' : 'Without Food'),
                        )
                        .toList(),
                  ),
                  _buildRow(
                    'Features',
                    pgs
                        .map(
                          (pg) => Text(
                            pg.features.isEmpty
                                ? '-'
                                : pg.features.join(', '),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                        .toList(),
                  ),
                  _buildRow(
                    'Location',
                    pgs
                        .map(
                          (pg) => Text(
                            pg.address,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                        .toList(),
                  ),
                  _buildRow(
                    'Contact',
                    pgs
                        .map(
                          (pg) => Text(
                            pg.contactPhone.isEmpty ? '-' : pg.contactPhone,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildRow(String label, List<Widget> cells) {
    return DataRow(
      cells: [
        DataCell(
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        ...cells.map(
          (widget) => DataCell(SizedBox(width: 150, child: widget)),
        ),
      ],
    );
  }
}

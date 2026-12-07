import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class AllPGsState extends Equatable {
  final List<PGModel> allPgs;
  final List<PGModel> filteredPgs;
  final List<String> favouritePgIds;
  final String searchQuery;
  final String selectedGender;
  final String acFilter;
  final String foodFilter;
  final Set<String> selectedSharing;
  final RangeValues rentRange;
  final bool rentFilterActive;
  final String sortBy;
  final bool showMap;
  final bool loading;

  const AllPGsState({
    this.allPgs = const [],
    this.filteredPgs = const [],
    this.favouritePgIds = const [],
    this.searchQuery = '',
    this.selectedGender = 'All',
    this.acFilter = 'All',
    this.foodFilter = 'All',
    this.selectedSharing = const {},
    this.rentRange = const RangeValues(2000, 30000),
    this.rentFilterActive = false,
    this.sortBy = 'Newest',
    this.showMap = false,
    this.loading = true,
  });

  AllPGsState copyWith({
    List<PGModel>? allPgs,
    List<PGModel>? filteredPgs,
    List<String>? favouritePgIds,
    String? searchQuery,
    String? selectedGender,
    String? acFilter,
    String? foodFilter,
    Set<String>? selectedSharing,
    RangeValues? rentRange,
    bool? rentFilterActive,
    String? sortBy,
    bool? showMap,
    bool? loading,
  }) {
    return AllPGsState(
      allPgs: allPgs ?? this.allPgs,
      filteredPgs: filteredPgs ?? this.filteredPgs,
      favouritePgIds: favouritePgIds ?? this.favouritePgIds,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedGender: selectedGender ?? this.selectedGender,
      acFilter: acFilter ?? this.acFilter,
      foodFilter: foodFilter ?? this.foodFilter,
      selectedSharing: selectedSharing ?? this.selectedSharing,
      rentRange: rentRange ?? this.rentRange,
      rentFilterActive: rentFilterActive ?? this.rentFilterActive,
      sortBy: sortBy ?? this.sortBy,
      showMap: showMap ?? this.showMap,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [
        allPgs,
        filteredPgs,
        favouritePgIds,
        searchQuery,
        selectedGender,
        acFilter,
        foodFilter,
        selectedSharing,
        rentRange,
        rentFilterActive,
        sortBy,
        showMap,
        loading,
      ];
}

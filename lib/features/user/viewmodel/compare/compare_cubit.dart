import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class CompareCubit extends Cubit<List<PGModel>> {
  CompareCubit() : super(const []);

  bool isSelected(String pgId) => state.any((p) => p.id == pgId);

  void toggle(PGModel pg) {
    final current = List<PGModel>.from(state);
    final idx = current.indexWhere((p) => p.id == pg.id);
    if (idx != -1) {
      current.removeAt(idx);
    } else {
      current.add(pg);
    }
    emit(current);
  }

  void setItems(List<PGModel> items) {
    emit(List<PGModel>.from(items));
  }

  void clear() {
    emit(const []);
  }
}

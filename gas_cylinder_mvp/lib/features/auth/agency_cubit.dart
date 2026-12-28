import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/repositories/agency_repository.dart';
import '../../core/storage/app_database_state.dart';

/// Lightweight change notifier Cubit exposing the latest [AppDatabaseState].
/// Screens call [refresh] after any mutation through [AgencyRepository].
class AgencyCubit extends Cubit<int> {
  AgencyCubit(this.repo) : super(0);

  final AgencyRepository repo;

  AppDatabaseState get data => repo.snapshot;

  void refresh() => emit(state + 1);
}

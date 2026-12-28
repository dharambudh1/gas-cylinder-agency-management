import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/repositories/agency_repository.dart';
import '../core/storage/local_database.dart';
import '../features/auth/auth_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  final localDb = LocalDatabase(prefs);
  await localDb.init();

  getIt.registerSingleton<LocalDatabase>(localDb);
  // Swap this single registration to RemoteAgencyRepository when adding PHP backend.
  getIt.registerSingleton<AgencyRepository>(LocalAgencyRepository(localDb));
  getIt.registerSingleton<AuthCubit>(AuthCubit());
}

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/prices_repository.dart';
import '../presentation/view_models/app_view_model.dart';
import 'api_client.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<ApiClient>(() => ApiClient(http.Client()));
  sl.registerLazySingleton<PricesRepository>(() => PricesRepository(sl(), sl()));
  sl.registerLazySingleton<AppViewModel>(() => AppViewModel(sl()));
}

import 'package:get_it/get_it.dart';

import '../config/app_config.dart';

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AppConfig>(() => const AppConfig());
    return this;
  }
}

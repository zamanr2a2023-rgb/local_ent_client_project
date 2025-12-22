import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/use_cases/sign_in.dart';
import '../../features/auth/domain/use_cases/sign_out.dart';

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AuthRepository>(() => FakeAuthRepository());
    registerFactory<SignInUseCase>(
      () => SignInUseCase(get<AuthRepository>()),
    );
    registerFactory<SignOutUseCase>(
      () => SignOutUseCase(get<AuthRepository>()),
    );
    return this;
  }
}

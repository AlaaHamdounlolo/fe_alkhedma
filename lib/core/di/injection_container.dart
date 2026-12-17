import 'package:get_it/get_it.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/auth_token_interceptor.dart';
import '../network/firebase_auth_token_provider.dart';
import '../storage/encrypted_storage_service.dart';
import '../../features/authentication/application/auth_cubit.dart';
import '../../features/authentication/data/auth_repository.dart';
import '../../features/booking/data/booking_draft_repository.dart';
import '../../features/booking/data/booking_request_repository.dart';

final sl = GetIt.instance;

Future<void> initDependencies({
  AppConfig? config,
  TokenProvider? tokenProvider,
  bool includeBookingDependencies = false,
}) async {
  if (!sl.isRegistered<AppConfig>()) {
    sl.registerLazySingleton<AppConfig>(
      () => config ?? AppConfig.fromEnvironment(),
    );
  }
  if (!sl.isRegistered<FirebaseAuthIdentityProvider>()) {
    sl.registerLazySingleton<FirebaseAuthIdentityProvider>(
      FirebaseAuthIdentityProvider.new,
    );
  }
  if (!sl.isRegistered<AuthTokenInterceptor>()) {
    final authTokenProvider = tokenProvider ?? FirebaseAuthTokenProvider().call;
    sl.registerLazySingleton<AuthTokenInterceptor>(
      () => AuthTokenInterceptor(tokenProvider: authTokenProvider),
    );
  }
  if (!sl.isRegistered<ApiClient>()) {
    sl.registerLazySingleton<ApiClient>(
      () => ApiClient(
        baseUrl: sl<AppConfig>().apiBaseUrl,
        authInterceptor: sl<AuthTokenInterceptor>(),
      ),
    );
  }
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepository(
        apiClient: sl<ApiClient>(),
        config: sl<AppConfig>(),
        identity: sl<FirebaseAuthIdentityProvider>(),
      ),
    );
  }
  if (!sl.isRegistered<AuthCubit>()) {
    sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));
  }
  if (includeBookingDependencies) {
    if (!sl.isRegistered<EncryptedStorageService>()) {
      sl.registerSingleton<EncryptedStorageService>(
        await EncryptedStorageService.open(),
      );
    }
    if (!sl.isRegistered<BookingRequestRepository>()) {
      sl.registerLazySingleton<BookingRequestRepository>(
        () => BookingRequestRepository(
          ApiBookingRequestRemoteDataSource(sl<ApiClient>()),
        ),
      );
    }
    if (!sl.isRegistered<BookingDraftPersistence>()) {
      sl.registerLazySingleton<BookingDraftPersistence>(
        () => EncryptedBookingDraftPersistence(sl<EncryptedStorageService>()),
      );
    }
  }
}

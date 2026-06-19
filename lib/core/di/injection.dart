// lib/core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

// Import Core & Utils
import 'package:loyalty_app/core/network/dio_client.dart';
import 'package:loyalty_app/core/utils/biometric_helper.dart';
import 'package:loyalty_app/core/utils/shared_prefs_helper.dart';
import 'package:loyalty_app/core/storage/token_storage.dart';

// Import Auth Feature (Chuẩn Feature-based)
import 'package:loyalty_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:loyalty_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:loyalty_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:loyalty_app/features/auth/presentation/controller/auth_bloc.dart';

// Import Các Feature Khác của ứng dụng
import 'package:loyalty_app/features/loyalty/data/datasources/member_remote_data_source.dart';
import 'package:loyalty_app/features/loyalty/data/repositories/mock_loyalty_repository.dart';
import 'package:loyalty_app/features/loyalty/data/repositories/loyalty_repository_impl.dart';
import 'package:loyalty_app/features/loyalty/domain/repositories/loyalty_repository.dart';
import 'package:loyalty_app/features/history/presentation/controller/history_bloc.dart';
import 'package:loyalty_app/features/home/presentation/controller/home_bloc.dart';
import 'package:loyalty_app/features/profile/presentation/controller/profile_bloc.dart';
import 'package:loyalty_app/features/rewards/presentation/controller/rewards_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ==========================================
  // 1. EXTERNAL & CORE TOOLS (Hạ tầng hệ thống)
  // ==========================================
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<SharedPrefsHelper>(() => SharedPrefsHelper(sl()));
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  sl.registerLazySingleton<BiometricHelper>(() => BiometricHelper());

  // Khởi tạo DioClient riêng lẻ
  final dioClient = DioClient();
  sl.registerLazySingleton<DioClient>(() => dioClient);
  sl.registerLazySingleton<Dio>(() => dioClient.dio);

  // ==========================================
  // 2. DATA SOURCES (Nguồn dữ liệu thô)
  // ==========================================
  // Lưu ý: Sửa tên Class từ AuthRemoteDataSourceImpl về AuthRemoteDataSource 
  // theo đúng tên lớp bạn đã viết trong file auth_remote_data_source.dart
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<MemberRemoteDataSource>(() => MemberRemoteDataSourceImpl(sl(), sl()));

  // ==========================================
  // 3. REPOSITORIES (Logic cấu trúc dữ liệu)
  // ==========================================
  // Đã cập nhật truyền tham số dạng đặt tên (Named Parameters) khớp với AuthRepositoryImpl
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      sharedPrefs: sl(),
      tokenStorage: sl(),
    ),
  );
  sl.registerLazySingleton<MockLoyaltyRepository>(() => MockLoyaltyRepository());
  sl.registerLazySingleton<LoyaltyRepository>(
    () => LoyaltyRepositoryImpl(
      remoteDataSource: sl(),
      mockRepository: sl(),
    ),
  );

  // ==========================================
  // 4. PRESENTATION LAYER (Quản lý trạng thái BLoC)
  // ==========================================
  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl(), sl(), sl(), sl()));
  sl.registerFactory<HomeBloc>(() => HomeBloc(sl()));
  sl.registerFactory<RewardsBloc>(() => RewardsBloc(sl()));
  sl.registerFactory<HistoryBloc>(() => HistoryBloc(sl()));
  sl.registerFactory<ProfileBloc>(() => ProfileBloc(sl()));
  sl<DioClient>().addAuthInterceptor(sl<TokenStorage>(), sl<AuthRepository>());
}
import 'package:dio/dio.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_response.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';

UserDto makeUser({
  String id = 'u1',
  String email = 'user@example.com',
  String displayName = 'Usuario Demo',
  UserRole role = UserRole.user,
  bool isActive = true,
  bool hasPassword = true,
  bool notificationsEnabled = true,
  String? language,
}) => UserDto(
  id: id,
  email: email,
  displayName: displayName,
  role: role,
  isActive: isActive,
  hasPassword: hasPassword,
  createdAt: DateTime.utc(2026, 1, 1),
  notificationsEnabled: notificationsEnabled,
  language: language,
);

AuthResponse makeAuthResponse(UserDto user, {String suffix = '1'}) => AuthResponse(
  accessToken: 'access-$suffix',
  accessTokenExpiresAt: DateTime.utc(2030, 1, 1),
  refreshToken: 'refresh-$suffix',
  user: user,
);

DioException dioError(int? status, {DioExceptionType? type, Object? data}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type:
        type ?? (status == null ? DioExceptionType.connectionError : DioExceptionType.badResponse),
    response: status == null
        ? null
        : Response<dynamic>(requestOptions: options, statusCode: status, data: data),
  );
}

class FakeTokenStorage implements TokenStorage {
  String? access;
  String? refresh;
  DateTime? expiry;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<DateTime?> readAccessTokenExpiry() async => expiry;

  @override
  Future<void> save(AuthResponse response) async {
    access = response.accessToken;
    refresh = response.refreshToken;
    expiry = response.accessTokenExpiresAt;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
    expiry = null;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    required this.storage,
    this.loginUser,
    this.meUser,
    this.loginError,
    this.meError,
  });

  final FakeTokenStorage storage;
  UserDto? loginUser;
  UserDto? meUser;
  Object? loginError;

  Object? meError;
  int meCalls = 0;
  final List<String> forgotRequests = [];
  int logoutCalls = 0;

  @override
  Future<AuthResponse> login(String email, String password) async {
    if (loginError != null) throw loginError!;
    final auth = makeAuthResponse(loginUser!);
    await storage.save(auth);
    return auth;
  }

  @override
  Future<UserDto> me() async {
    meCalls++;
    if (meError != null) throw meError!;
    return meUser!;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    await storage.clear();
  }

  Object? profileError;
  final List<({String? displayName, bool? notificationsEnabled})> profileUpdates = [];

  @override
  Future<UserDto> updateProfile({String? displayName, bool? notificationsEnabled}) async {
    if (profileError != null) throw profileError!;
    profileUpdates.add((displayName: displayName, notificationsEnabled: notificationsEnabled));
    meUser = (meUser ?? loginUser ?? makeUser()).copyWith(
      displayName: displayName,
      notificationsEnabled: notificationsEnabled,
    );
    return meUser!;
  }

  Object? languageError;
  final List<String> languageUpdates = [];

  @override
  Future<UserDto> updateLanguage(String language) async {
    if (languageError != null) throw languageError!;
    languageUpdates.add(language);
    final base = meUser ?? loginUser ?? makeUser();
    meUser = makeUser(
      id: base.id,
      email: base.email,
      displayName: base.displayName,
      language: language,
    );
    return meUser!;
  }

  @override
  Future<void> forgotPassword(String email) async => forgotRequests.add(email);

  @override
  Future<AuthResponse> refresh() => throw UnimplementedError();

  @override
  Future<void> setPassword(String token, String password) => throw UnimplementedError();
}

class FixedAuthController extends AuthController {
  FixedAuthController(this.fixed);

  final AuthState fixed;

  @override
  AuthState build() => fixed;
}

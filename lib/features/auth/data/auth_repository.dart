import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/data/auth_requests.dart';

part 'auth_repository.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    AuthRepository(ref.watch(apiClientProvider));

/// Every method throws an [AuthFailure] already classified for its call, so
/// screens only switch on the failure type.
class AuthRepository {
  const AuthRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<T> _call<T>(
    ApiRequest<T> request, [
    AuthErrorContext context = AuthErrorContext.general,
  ]) async {
    try {
      return await _api.run(request);
    } catch (error) {
      throw classifyAuthError(error, context);
    }
  }

  Future<TokenPair> login({
    required String emailOrUsername,
    required String password,
  }) async {
    final tokens = await _call(
      LoginRequest(emailOrUsername: emailOrUsername, password: password),
      AuthErrorContext.signIn,
    );
    if (!tokens.isComplete) throw const OtherFailure();
    return tokens;
  }

  Future<LoggedInUser> loggedInUser() => _call(LoggedInUserRequest());

  Future<UserConfig> userConfiguration() => _call(UserConfigurationRequest());

  Future<List<BusinessSummary>> businessesForUser() =>
      _call(BusinessesForUserRequest());

  Future<void> activateBusiness(String businessId) =>
      _call(ActivateBusinessRequest(businessId: businessId));

  Future<void> sendOtp(String emailOrUsername) =>
      _call(SendOtpRequest(emailOrUsername: emailOrUsername));

  Future<void> validateOtp(String otp) =>
      _call(ValidateOtpRequest(otp: otp), AuthErrorContext.otp);

  /// Returns the user id for [setPasscode].
  Future<String> setAccountPassword({
    required String otp,
    required String newPassword,
    required String confirmationPassword,
  }) => _call(
    SetAccountPasswordRequest(
      otp: otp,
      newPassword: newPassword,
      confirmationPassword: confirmationPassword,
    ),
    AuthErrorContext.codeConsumer,
  );

  Future<TokenPair> setPasscode({
    required String userId,
    required String passcode,
  }) async {
    final tokens = await _call(
      SetPasscodeRequest(
        userId: userId,
        passcode: passcode,
        secretKey: Environment.secretKey,
      ),
    );
    if (!tokens.isComplete) throw const OtherFailure();
    return tokens;
  }

  Future<void> initiatePasswordReset(String emailOrUsername) =>
      _call(InitiatePasswordResetRequest(emailOrUsername: emailOrUsername));

  Future<void> resetPassword({
    required String otp,
    required String newPassword,
    required String confirmationPassword,
  }) => _call(
    ResetPasswordRequest(
      otp: otp,
      newPassword: newPassword,
      confirmationPassword: confirmationPassword,
    ),
    AuthErrorContext.codeConsumer,
  );

  Future<void> initiatePasscodeReset(String userId) =>
      _call(InitiatePasscodeResetRequest(userId: userId));

  Future<void> resetPasscode({required String otp, required String passcode}) =>
      _call(
        ResetPasscodeRequest(otp: otp, passcode: passcode),
        AuthErrorContext.codeConsumer,
      );

  /// A refusal comes back as [WrongPasscodeFailure]; the session controller
  /// counts those.
  Future<void> verifyPasscode({
    required String userId,
    required String passcode,
  }) => _call(
    VerifyPasscodeRequest(userId: userId, passcode: passcode),
    AuthErrorContext.passcode,
  );

  /// The portal synthesises the email from the phone; returns the user id.
  Future<String> registerUser({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
  }) => _call(
    RegisterUserRequest(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      username: phone,
      email: '$phone@gmail.com',
      password: password,
    ),
    AuthErrorContext.register,
  );

  Future<void> activateAccount(String otp) =>
      _call(ActivateAccountRequest(otp: otp), AuthErrorContext.otp);

  Future<void> unlockAccount(String otp) =>
      _call(UnlockAccountRequest(otp: otp), AuthErrorContext.codeConsumer);

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmationPassword,
  }) => _call(
    UpdatePasswordRequest(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmationPassword: confirmationPassword,
    ),
  );

  Future<void> updatePasscode({
    required String currentPasscode,
    required String newPasscode,
    required String confirmationPasscode,
  }) => _call(
    UpdatePasscodeRequest(
      currentPasscode: currentPasscode,
      newPasscode: newPasscode,
      confirmationPasscode: confirmationPasscode,
    ),
  );
}

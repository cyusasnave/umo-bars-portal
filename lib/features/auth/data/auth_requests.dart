import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';

// Calls made before a session exists send no token, so a 401 there (wrong
// password, wrong code) never triggers the refresh interceptor.

String _decodeId(Object? body) =>
    decodeObject(body, (json) => json['id']?.toString() ?? '');

TokenPair _decodeTokens(Object? body) => decodeObject(body, TokenPair.fromJson);

class LoginRequest extends ApiRequest<TokenPair> {
  LoginRequest({required String emailOrUsername, required String password})
    : super(
        path: '/auth/login',
        method: HttpMethod.post,
        requiresAuthentication: false,
        body: {'emailOrUsername': emailOrUsername, 'password': password},
        decoder: _decodeTokens,
      );
}

class LoggedInUserRequest extends ApiRequest<LoggedInUser> {
  LoggedInUserRequest({super.cancelToken})
    : super(
        path: '/auth/user/logged-in-user',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, LoggedInUser.fromJson),
      );
}

class UserConfigurationRequest extends ApiRequest<UserConfig> {
  UserConfigurationRequest({super.cancelToken})
    : super(
        path: '/administration/user/configuration',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, UserConfig.fromJson),
      );
}

class BusinessesForUserRequest extends ApiRequest<List<BusinessSummary>> {
  BusinessesForUserRequest({super.cancelToken})
    : super(
        path: '/administration/business/user',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, BusinessSummary.fromJson),
      );
}

class ActivateBusinessRequest extends ApiRequest<String?> {
  ActivateBusinessRequest({required String businessId})
    : super(
        path: '/administration/business/activate/$businessId',
        method: HttpMethod.post,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

class SendOtpRequest extends ApiRequest<String?> {
  SendOtpRequest({required String emailOrUsername})
    : super(
        path: '/auth/send-otp',
        method: HttpMethod.post,
        requiresAuthentication: false,
        body: {'emailOrUsername': emailOrUsername},
        decoder: decodeAck,
      );
}

class ValidateOtpRequest extends ApiRequest<String?> {
  ValidateOtpRequest({required String otp})
    : super(
        path: '/auth/validate-otp/${Uri.encodeComponent(otp)}',
        method: HttpMethod.post,
        requiresAuthentication: false,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

/// Returns the user id (`data.id`) that passcode/set needs.
class SetAccountPasswordRequest extends ApiRequest<String> {
  SetAccountPasswordRequest({
    required String otp,
    required String newPassword,
    required String confirmationPassword,
  }) : super(
         path: '/auth/set-account-password/${Uri.encodeComponent(otp)}',
         method: HttpMethod.patch,
         requiresAuthentication: false,
         body: {
           'newPassword': newPassword,
           'confirmationPassword': confirmationPassword,
         },
         decoder: _decodeId,
       );
}

class SetPasscodeRequest extends ApiRequest<TokenPair> {
  SetPasscodeRequest({
    required String userId,
    required String passcode,
    required String secretKey,
  }) : super(
         path: '/auth/passcode/set/$userId',
         method: HttpMethod.post,
         requiresAuthentication: false,
         queryParameters: {'secretKey': secretKey},
         body: {'passcode': passcode},
         decoder: _decodeTokens,
       );
}

class InitiatePasswordResetRequest extends ApiRequest<String?> {
  InitiatePasswordResetRequest({required String emailOrUsername})
    : super(
        path: '/auth/initiate-password-reset',
        method: HttpMethod.post,
        requiresAuthentication: false,
        body: {'emailOrUsername': emailOrUsername},
        decoder: decodeAck,
      );
}

class ResetPasswordRequest extends ApiRequest<String?> {
  ResetPasswordRequest({
    required String otp,
    required String newPassword,
    required String confirmationPassword,
  }) : super(
         path: '/auth/reset-password/${Uri.encodeComponent(otp)}',
         method: HttpMethod.patch,
         requiresAuthentication: false,
         body: {
           'newPassword': newPassword,
           'confirmationPassword': confirmationPassword,
         },
         decoder: decodeAck,
       );
}

class InitiatePasscodeResetRequest extends ApiRequest<String?> {
  InitiatePasscodeResetRequest({required String userId})
    : super(
        path: '/auth/passcode/initiate-reset/$userId',
        method: HttpMethod.post,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

class ResetPasscodeRequest extends ApiRequest<String?> {
  ResetPasscodeRequest({required String otp, required String passcode})
    : super(
        path: '/auth/passcode/reset/${Uri.encodeComponent(otp)}',
        method: HttpMethod.patch,
        body: {'passcode': passcode},
        decoder: decodeAck,
      );
}

class VerifyPasscodeRequest extends ApiRequest<String?> {
  VerifyPasscodeRequest({required String userId, required String passcode})
    : super(
        path: '/auth/passcode/verify/$userId',
        method: HttpMethod.post,
        body: {'passcode': passcode},
        decoder: decodeAck,
      );
}

/// Returns the new user id (`data.id`).
class RegisterUserRequest extends ApiRequest<String> {
  RegisterUserRequest({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) : super(
         path: '/auth/register/user',
         method: HttpMethod.post,
         requiresAuthentication: false,
         body: {
           'firstName': firstName,
           'lastName': lastName,
           'username': username,
           'email': email,
           'password': password,
         },
         decoder: _decodeId,
       );
}

class ActivateAccountRequest extends ApiRequest<String?> {
  ActivateAccountRequest({required String otp})
    : super(
        path: '/auth/activate-account/${Uri.encodeComponent(otp)}',
        method: HttpMethod.patch,
        requiresAuthentication: false,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

class UnlockAccountRequest extends ApiRequest<String?> {
  UnlockAccountRequest({required String otp})
    : super(
        path: '/auth/unlock-account/${Uri.encodeComponent(otp)}',
        method: HttpMethod.patch,
        requiresAuthentication: false,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

class UpdatePasswordRequest extends ApiRequest<String?> {
  UpdatePasswordRequest({
    required String currentPassword,
    required String newPassword,
    required String confirmationPassword,
  }) : super(
         path: '/auth/user/update-password',
         method: HttpMethod.patch,
         body: {
           'currentPassword': currentPassword,
           'newPassword': newPassword,
           'confirmationPassword': confirmationPassword,
         },
         decoder: decodeAck,
       );
}

class UpdatePasscodeRequest extends ApiRequest<String?> {
  UpdatePasscodeRequest({
    required String currentPasscode,
    required String newPasscode,
    required String confirmationPasscode,
  }) : super(
         path: '/auth/user/update-passcode',
         method: HttpMethod.patch,
         body: {
           'currentPasscode': currentPasscode,
           'newPasscode': newPasscode,
           'confirmationPasscode': confirmationPasscode,
         },
         decoder: decodeAck,
       );
}

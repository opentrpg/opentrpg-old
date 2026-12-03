import 'dart:io';

import 'package:dio/dio.dart';

import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';
import '../auth/auth_repository.dart' show SessionExpiredException;
import 'problem_details.dart';
import 'require_server_interceptor.dart';

export 'problem_details.dart';

CoreLocalizations _strings() => lookupCoreLocalizations(deviceLocale());

String get networkErrorMessage => _strings().apiErrorNetwork;

const _networkTypes = {
  DioExceptionType.connectionError,
  DioExceptionType.connectionTimeout,
  DioExceptionType.sendTimeout,
  DioExceptionType.receiveTimeout,
  DioExceptionType.badCertificate,
};

bool isNetworkFailure(Object error) =>
    error is DioException && (_networkTypes.contains(error.type) || error.error is SocketException);

bool isSessionEnded(Object error) =>
    error is DioException && error.error is SessionExpiredException;

String describeApiError(Object error, {Map<int, String> byStatus = const {}}) {
  final strings = _strings();
  if (error is! DioException) return strings.apiErrorUnexpected;
  if (error.error is ServerNotConfiguredException) return strings.apiErrorServerNotConfigured;
  if (isSessionEnded(error)) return strings.apiErrorSessionExpired;

  final status = error.response?.statusCode;
  if (status != null && byStatus.containsKey(status)) {
    return byStatus[status]!;
  }

  if (isNetworkFailure(error)) return strings.apiErrorNetwork;

  return switch (status) {
    400 => strings.apiErrorBadRequest,
    401 => strings.apiErrorSessionExpired,
    403 => strings.apiErrorForbidden,
    404 => strings.apiErrorNotFound,
    409 => strings.apiErrorConflict,
    final s? when s >= 500 => strings.apiErrorServer,
    _ => strings.apiErrorUnexpected,
  };
}

Map<int, String> get campaignErrorMessages {
  final strings = _strings();
  return {
    400: strings.apiErrorCampaignBadRequest,
    403: strings.apiErrorCampaignForbidden,
    404: strings.apiErrorCampaignNotFound,
    409: strings.apiErrorCampaignConflict,
  };
}

String describeCampaignError(Object error, {Map<int, String> byStatus = const {}}) =>
    describeApiError(error, byStatus: {...campaignErrorMessages, ...byStatus});

Map<int, String> get characterErrorMessages {
  final strings = _strings();
  return {
    400: strings.apiErrorCharacterBadRequest,
    403: strings.apiErrorCharacterForbidden,
    404: strings.apiErrorCharacterNotFound,
    409: strings.apiErrorCharacterConflict,
  };
}

String describeCharacterError(Object error, {Map<int, String> byStatus = const {}}) =>
    describeApiError(error, byStatus: {...characterErrorMessages, ...byStatus});

Map<int, String> get itemErrorMessages {
  final strings = _strings();
  return {
    400: strings.apiErrorItemBadRequest,
    403: strings.apiErrorForbiddenShort,
    404: strings.apiErrorItemNotFound,
    409: strings.apiErrorConflict,
  };
}

String describeItemError(Object error, {Map<int, String> byStatus = const {}}) {
  if (error is DioException && error.response?.statusCode == 400) {
    final detail = problemDetail(error);
    if (detail != null) return detail;
  }
  return describeApiError(error, byStatus: {...itemErrorMessages, ...byStatus});
}

Map<int, String> get contentErrorMessages {
  final strings = _strings();
  return {
    403: strings.apiErrorForbiddenShort,
    404: strings.apiErrorContentNotFound,
    413: strings.apiErrorContentTooLarge,
  };
}

String describeContentError(Object error, {Map<int, String> byStatus = const {}}) {
  if (error is DioException && error.response?.statusCode == 400) {
    final detail = problemDetail(error);
    if (detail != null && !byStatus.containsKey(400)) return detail;
  }
  return describeApiError(error, byStatus: {...contentErrorMessages, ...byStatus});
}

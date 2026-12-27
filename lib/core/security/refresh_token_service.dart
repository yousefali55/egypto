import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/models/refresh_request_model.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:flutter/foundation.dart';

class RefreshTokenService {
  final ApiService _apiService;
  final TokenStorage _tokenStorage;
  _CredentialRefreshOperation? _inFlightRefresh;

  RefreshTokenService({required this._apiService, required this._tokenStorage});

  Future<bool> refreshToken() async {
    final snapshot = await _tokenStorage.readCredentialSnapshot();
    final activeRefresh = _inFlightRefresh;
    if (activeRefresh != null &&
        activeRefresh.snapshot.accessToken == snapshot.accessToken &&
        activeRefresh.snapshot.refreshToken == snapshot.refreshToken) {
      _log('Joining in-flight refresh for the current credential snapshot.');
      return activeRefresh.result;
    }

    final refreshToken = snapshot.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      _log('Refresh unavailable (refresh token missing).');
      return false;
    }

    late final Future<bool> refresh;
    refresh = _refreshCoordinated(snapshot).whenComplete(() {
      if (identical(_inFlightRefresh?.result, refresh)) {
        _inFlightRefresh = null;
      }
    });
    _inFlightRefresh = _CredentialRefreshOperation(snapshot, refresh);
    return refresh;
  }

  Future<bool> _refreshCoordinated(CredentialSnapshot snapshot) async {
    final refreshToken = snapshot.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      _log('Refresh unavailable (refresh token missing).');
      return false;
    }

    try {
      _log('Refresh attempt started.');
      final response = await _apiService.refreshToken(
        RefreshRequestModel(refreshToken: refreshToken),
      );

      if (response.accessToken.isEmpty || response.refreshToken.isEmpty) {
        await _tokenStorage.clearTokensIfSnapshot(snapshot: snapshot);
        throw const FormatException('Refresh response contains empty tokens.');
      }

      final persisted = await _tokenStorage.saveTokenIfSnapshot(
        snapshot: snapshot,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      if (!persisted) {
        final newerSnapshot = await _tokenStorage.readCredentialSnapshot();
        if (newerSnapshot.isComplete) {
          _log('Stale refresh result discarded; newer credentials preserved.');
          return true;
        }
        _log(
          'Stale refresh result ignored; newer credential state was not overwritten.',
        );
        return false;
      }

      _log('Refresh succeeded; returned credentials were persisted.');
      return true;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401 || statusCode == 403) {
        _log('Refresh rejected with HTTP $statusCode.');
        await _tokenStorage.clearTokensIfSnapshot(snapshot: snapshot);
        return false;
      }

      if (statusCode == null &&
          (error.error is TypeError || error.error is FormatException)) {
        _log('Refresh response type was malformed.');
        await _tokenStorage.clearTokensIfSnapshot(snapshot: snapshot);
        rethrow;
      }

      _log('Refresh failed temporarily (${_errorCategory(error)}).');
      rethrow;
    } on FormatException catch (error) {
      _log('Refresh response was invalid (${error.runtimeType}).');
      await _tokenStorage.clearTokensIfSnapshot(snapshot: snapshot);
      rethrow;
    } catch (error) {
      _log('Refresh failed (${error.runtimeType}).');
      rethrow;
    }
  }

  String _errorCategory(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode != null) return 'HTTP $statusCode';
    return error.type.name;
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[Auth] $message');
  }
}

class _CredentialRefreshOperation {
  const _CredentialRefreshOperation(this.snapshot, this.result);

  final CredentialSnapshot snapshot;
  final Future<bool> result;
}

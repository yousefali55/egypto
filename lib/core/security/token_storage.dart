import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CredentialSnapshot {
  const CredentialSnapshot({
    required this.accessToken,
    required this.refreshToken,
  });

  final String? accessToken;
  final String? refreshToken;

  bool get isComplete =>
      accessToken != null &&
      accessToken!.isNotEmpty &&
      refreshToken != null &&
      refreshToken!.isNotEmpty;
}

class TokenStorage {
  static const _accessTokenKey = 'accessToken';
  static const _refreshTokenKey = 'refreshToken';

  final FlutterSecureStorage _storage;
  Future<void> _pairMutation = Future<void>.value();

  TokenStorage(this._storage);

  Future<void> saveToken({
    required String accessToken,
    required String refreshToken,
  }) => _runPairMutation(() async {
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
      _log('Token write succeeded (access=true, refresh=true).');
    } catch (error) {
      _log('Token write failed (${error.runtimeType}).');
      await _rollbackFailedSave();
      rethrow;
    }
  });

  Future<CredentialSnapshot> readCredentialSnapshot() =>
      _runPairMutation(_readCredentialSnapshotWithinMutation);

  Future<bool> saveTokenIfSnapshot({
    required CredentialSnapshot snapshot,
    required String accessToken,
    required String refreshToken,
  }) => _runPairMutation(() async {
    final current = await _readCredentialSnapshotWithinMutation();
    if (current.accessToken != snapshot.accessToken ||
        current.refreshToken != snapshot.refreshToken) {
      return false;
    }

    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
      _log('Rotated credentials persisted (snapshot matched).');
      return true;
    } catch (error) {
      _log('Rotated credential write failed (${error.runtimeType}).');
      await _rollbackFailedSave();
      rethrow;
    }
  });

  Future<void> clearTokensIfSnapshot({required CredentialSnapshot snapshot}) =>
      _runPairMutation(() async {
        final current = await _readCredentialSnapshotWithinMutation();
        if (current.accessToken != snapshot.accessToken ||
            current.refreshToken != snapshot.refreshToken) {
          _log('Credential cleanup skipped because the snapshot changed.');
          return;
        }

        Object? firstDeleteError;
        try {
          await _storage.delete(key: _accessTokenKey);
        } catch (error) {
          firstDeleteError = error;
        }
        try {
          await _storage.delete(key: _refreshTokenKey);
        } catch (error) {
          firstDeleteError ??= error;
        }

        if (firstDeleteError != null) {
          _log('Snapshot credential cleanup was incomplete.');
          throw firstDeleteError;
        }
        _log('Credentials cleared for the matching refresh snapshot.');
      });

  Future<CredentialSnapshot> _readCredentialSnapshotWithinMutation() async {
    final accessToken = await _storage.read(key: _accessTokenKey);
    final refreshToken = await _storage.read(key: _refreshTokenKey);
    return CredentialSnapshot(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<T> _runPairMutation<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _pairMutation = _pairMutation.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<void> _rollbackFailedSave() async {
    var cleanupComplete = true;

    try {
      await _storage.delete(key: _accessTokenKey);
    } catch (_) {
      cleanupComplete = false;
    }

    try {
      await _storage.delete(key: _refreshTokenKey);
    } catch (_) {
      cleanupComplete = false;
    }

    _log(
      cleanupComplete
          ? 'Token rollback cleanup succeeded.'
          : 'Token rollback cleanup was incomplete.',
    );
  }

  Future<String?> getAccessToken() async {
    try {
      await _pairMutation;
      final accessToken = await _storage.read(key: _accessTokenKey);
      if (accessToken == null || accessToken.isEmpty) {
        _log('Access token read (present=false).');
        return null;
      }
      final refreshToken = await _storage.read(key: _refreshTokenKey);
      if (refreshToken == null || refreshToken.isEmpty) {
        try {
          await clearTokens();
        } catch (_) {}
        _log('Access token read (present=false due to missing refresh token).');
        return null;
      }
      _log('Access token read (present=true).');
      return accessToken;
    } catch (error) {
      _log('Access token read failed (${error.runtimeType}).');
      rethrow;
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      await _pairMutation;
      final refreshToken = await _storage.read(key: _refreshTokenKey);
      if (refreshToken == null || refreshToken.isEmpty) {
        final accessToken = await _storage.read(key: _accessTokenKey);
        if (accessToken != null && accessToken.isNotEmpty) {
          try {
            await clearTokens();
          } catch (_) {}
        }
        _log('Refresh token read (present=false).');
        return null;
      }
      _log('Refresh token read (present=true).');
      return refreshToken;
    } catch (error) {
      _log('Refresh token read failed (${error.runtimeType}).');
      rethrow;
    }
  }

  Future<void> clearTokens() async {
    await _runPairMutation(() async {
      Object? firstDeleteError;

      try {
        await _storage.delete(key: _accessTokenKey);
      } catch (error) {
        firstDeleteError = error;
      }

      try {
        await _storage.delete(key: _refreshTokenKey);
      } catch (error) {
        firstDeleteError ??= error;
      }

      if (firstDeleteError == null) {
        _log('Token delete succeeded (access=true, refresh=true).');
      } else {
        _log('Token delete cleanup was incomplete.');
        throw firstDeleteError;
      }
    });
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[Auth] $message');
  }
}

import '../api/api_client.dart';
import '../api/api_paths.dart';
import 'push_constants.dart';

class PushTokenApi {
  PushTokenApi(this._client);

  final ApiClient _client;

  Future<void> register({
    required String fcmToken,
    String? apnsToken,
  }) async {
    await _client.post<void>(
      ApiPaths.notificationTokens,
      data: {
        'fcmToken': fcmToken,
        'apnsToken': apnsToken,
        'clientApp': prochatPushClientApp,
      },
      options: await _client.authHeaders(),
    );
  }

  Future<void> update({
    required String fcmToken,
    String? apnsToken,
  }) async {
    await _client.put<void>(
      ApiPaths.notificationTokenUpdate,
      data: {
        'fcmToken': fcmToken,
        'apnsToken': apnsToken,
        'clientApp': prochatPushClientApp,
      },
      options: await _client.authHeaders(),
    );
  }
}

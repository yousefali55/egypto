import 'package:json_annotation/json_annotation.dart';
part 'refresh_response_model.g.dart';

@JsonSerializable()
class RefreshResponseModel {
  final String accessToken;
  final String refreshToken;

  const RefreshResponseModel({
    required this.accessToken,
    required this.refreshToken,
  });

  factory RefreshResponseModel.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Refresh response must be a JSON object.');
    }

    final accessToken = value['accessToken'];
    final refreshToken = value['refreshToken'];
    if (accessToken is! String ||
        accessToken.trim().isEmpty ||
        refreshToken is! String ||
        refreshToken.trim().isEmpty) {
      throw const FormatException(
        'Refresh response contains missing or invalid tokens.',
      );
    }

    return RefreshResponseModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Map<String, dynamic> toJson() => _$RefreshResponseModelToJson(this);
}

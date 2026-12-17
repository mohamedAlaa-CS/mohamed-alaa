import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AppStoreMedia {
  const AppStoreMedia({this.coverImageUrl, this.screenshotUrls = const []});

  final String? coverImageUrl;
  final List<String> screenshotUrls;
}

class AppStoreMediaException implements Exception {
  const AppStoreMediaException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppStoreMediaService {
  const AppStoreMediaService(this._client);

  final http.Client _client;

  Future<AppStoreMedia> lookup(String appStoreUrl) async {
    final uri = Uri.tryParse(appStoreUrl);
    final appId =
        uri == null
            ? null
            : RegExp(r'/id(\d+)$').firstMatch(uri.path)?.group(1);
    if (appId == null) {
      throw const AppStoreMediaException('App Store URL has no app ID.');
    }

    final market =
        uri!.pathSegments.isNotEmpty &&
                RegExp(r'^[a-z]{2}$').hasMatch(uri.pathSegments.first)
            ? uri.pathSegments.first
            : 'eg';
    final lookupUri = Uri.https('itunes.apple.com', '/lookup', {
      'id': appId,
      'country': market,
    });
    final response = await _client
        .get(lookupUri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw AppStoreMediaException(
        'App Store lookup failed with status ${response.statusCode}.',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const AppStoreMediaException('App Store returned invalid JSON.');
    }
    if (decoded is! Map<String, dynamic> || decoded['results'] is! List) {
      throw const AppStoreMediaException('App Store returned invalid data.');
    }

    final results = decoded['results'] as List<dynamic>;
    if (results.isEmpty || results.first is! Map<String, dynamic>) {
      throw const AppStoreMediaException('No App Store listing was found.');
    }

    final result = results.first as Map<String, dynamic>;
    final coverImageUrl = _validImageUrl(result['artworkUrl512']);
    final screenshots = result['screenshotUrls'];
    final screenshotUrls =
        screenshots is List
            ? screenshots.map(_validImageUrl).whereType<String>().toList()
            : <String>[];

    if (coverImageUrl == null && screenshotUrls.isEmpty) {
      throw const AppStoreMediaException(
        'The App Store listing has no available images.',
      );
    }

    return AppStoreMedia(
      coverImageUrl: coverImageUrl,
      screenshotUrls: screenshotUrls,
    );
  }

  String? _validImageUrl(dynamic value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return null;
    }
    return value;
  }
}

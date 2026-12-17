import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mohamed_alaa/features/portfolio/data/services/app_store_media_service.dart';

void main() {
  test('lookup returns app artwork and iPhone screenshots', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'itunes.apple.com');
      expect(request.url.queryParameters['id'], '6740160225');
      expect(request.url.queryParameters['country'], 'eg');
      return http.Response(
        jsonEncode({
          'results': [
            {
              'artworkUrl512': 'https://images.example.com/icon.jpg',
              'screenshotUrls': ['https://images.example.com/screenshot.jpg'],
            },
          ],
        }),
        200,
      );
    });

    final media = await AppStoreMediaService(
      client,
    ).lookup('https://apps.apple.com/eg/app/mudir-app/id6740160225');

    expect(media.coverImageUrl, 'https://images.example.com/icon.jpg');
    expect(media.screenshotUrls, ['https://images.example.com/screenshot.jpg']);
  });

  test('lookup reports listings with no media as unavailable', () async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode({'results': []}), 200),
    );

    expect(
      () => AppStoreMediaService(
        client,
      ).lookup('https://apps.apple.com/eg/app/al-rodwan/id6746551196'),
      throwsA(isA<AppStoreMediaException>()),
    );
  });
}

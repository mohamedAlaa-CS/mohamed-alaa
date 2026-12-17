import 'package:flutter_test/flutter_test.dart';
import 'package:mohamed_alaa/features/portfolio/data/models/project_model.dart';

void main() {
  test('ProjectModel.fromJson parses cover_image_url and screenshot_urls from Supabase', () {
    final model = ProjectModel.fromJson({
      'id': 1,
      'title': 'Good Doctor',
      'description': 'Medical exam prep and notebook app',
      'tags': ['Flutter', 'Supabase'],
      'color': '#0F766E',
      'cover_image_url':
          'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/cover.jpg',
      'screenshot_urls': [
        'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/1.jpg',
        '  ',
        'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/2.jpg',
      ],
    });

    expect(
      model.coverImageUrl,
      'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/cover.jpg',
    );
    expect(model.screenshotUrls, [
      'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/1.jpg',
      'https://ngmogrthiidailpwwwnm.supabase.co/storage/v1/object/public/project-images/good-doctor/2.jpg',
    ]);
  });

  test('ProjectModel.withAppStoreMedia preserves Supabase images when present', () {
    final model = ProjectModel.fromJson({
      'id': 1,
      'title': 'Good Doctor',
      'description': 'Medical app',
      'tags': ['Flutter'],
      'color': '#0F766E',
      'cover_image_url': 'https://supabase.example.com/cover.jpg',
      'screenshot_urls': ['https://supabase.example.com/1.jpg'],
    });

    final merged = model.withAppStoreMedia(
      coverImageUrl: 'https://itunes.example.com/cover.jpg',
      screenshotUrls: const ['https://itunes.example.com/1.jpg'],
      mediaUnavailable: true,
    );

    expect(merged.coverImageUrl, 'https://supabase.example.com/cover.jpg');
    expect(merged.screenshotUrls, ['https://supabase.example.com/1.jpg']);
    expect(merged.mediaUnavailable, isFalse);
  });
}

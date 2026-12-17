import '../../domain/entities/project.dart';

/// Maps a Supabase `projects` table row to a [Project] entity.
class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    required super.description,
    required super.tags,
    required super.color,
    super.githubUrl,
    super.playStoreUrl,
    super.appStoreUrl,
    super.coverImageUrl,
    super.screenshotUrls,
    super.mediaUnavailable,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final rawCoverUrl = (json['cover_image_url'] as String?)?.trim();
    final rawScreenshots = json['screenshot_urls'];
    final screenshotUrls =
        rawScreenshots is List
            ? rawScreenshots
                .whereType<String>()
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList()
            : <String>[];

    return ProjectModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      color: json['color'] as String? ?? '#6C63FF',
      githubUrl: json['github_url'] as String?,
      playStoreUrl: json['play_store_url'] as String?,
      appStoreUrl: json['app_store_url'] as String?,
      coverImageUrl:
          (rawCoverUrl != null && rawCoverUrl.isNotEmpty) ? rawCoverUrl : null,
      screenshotUrls: screenshotUrls,
    );
  }

  ProjectModel withAppStoreMedia({
    String? coverImageUrl,
    List<String> screenshotUrls = const [],
    bool mediaUnavailable = false,
  }) {
    final resolvedCover = this.coverImageUrl ?? coverImageUrl;
    final resolvedScreenshots =
        this.screenshotUrls.isNotEmpty ? this.screenshotUrls : screenshotUrls;
    final hasAnyMedia =
        resolvedCover != null || resolvedScreenshots.isNotEmpty;

    return ProjectModel(
      id: id,
      title: title,
      description: description,
      tags: tags,
      color: color,
      githubUrl: githubUrl,
      playStoreUrl: playStoreUrl,
      appStoreUrl: appStoreUrl,
      coverImageUrl: resolvedCover,
      screenshotUrls: resolvedScreenshots,
      mediaUnavailable: hasAnyMedia ? false : mediaUnavailable,
    );
  }
}

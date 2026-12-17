import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../models/project_model.dart';
import '../services/app_store_media_service.dart';

/// Supabase implementation of [ProjectRepository].
class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl(this._client, this._appStoreMediaService);

  final SupabaseClient _client;
  final AppStoreMediaService _appStoreMediaService;

  @override
  Future<List<Project>> getProjects() async {
    try {
      final response = await _client
          .from('projects')
          .select()
          .order('sort_order', ascending: true);

      final projects =
          (response as List<dynamic>)
              .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
              .toList();

      return Future.wait(
        projects.map((project) async {
          final hasSupabaseCover = project.coverImageUrl != null;
          final hasSupabaseScreenshots = project.screenshotUrls.isNotEmpty;
          if (hasSupabaseCover && hasSupabaseScreenshots) return project;

          final appStoreUrl = project.appStoreUrl;
          if (appStoreUrl == null || appStoreUrl.isEmpty) return project;

          try {
            final media = await _appStoreMediaService.lookup(appStoreUrl);
            return project.withAppStoreMedia(
              coverImageUrl: media.coverImageUrl,
              screenshotUrls: media.screenshotUrls,
            );
          } on AppStoreMediaException {
            return project.withAppStoreMedia(mediaUnavailable: true);
          } on http.ClientException {
            return project.withAppStoreMedia(mediaUnavailable: true);
          } on TimeoutException {
            return project.withAppStoreMedia(mediaUnavailable: true);
          }
        }),
      );
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch projects: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error fetching projects: $e');
    }
  }
}

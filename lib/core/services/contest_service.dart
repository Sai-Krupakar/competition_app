import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'dart:typed_data';

import '../models/contest_model.dart';
import '../models/submission_model.dart';
import '../config/supabase_config.dart';

class ContestService {
  final _supabase = Supabase.instance.client;

  Future<List<Contest>> getContests() async {
    try {
      final response = await _supabase
          .from('contests')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Contest.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load contests: $e');
    }
  }

  Future<Contest> getContest(String contestId) async {
    try {
      final response = await _supabase
          .from('contests')
          .select()
          .eq('id', contestId)
          .single();

      return Contest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load contest: $e');
    }
  }

  Future<void> createContest({
    required String title,
    required String description,
    required String contestType,
    required DateTime startDate,
    required DateTime endDate,
    required String createdBy,
  }) async {
    try {
      await _supabase.from('contests').insert({
        'title': title,
        'description': description,
        'contest_type': contestType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'status': 'active',
        'created_by': createdBy,
      });
    } catch (e) {
      throw Exception('Failed to create contest: $e');
    }
  }

  Future<List<Submission>> getSubmissions(String contestId) async {
    try {
      final response = await _supabase
          .from('submissions')
          .select()
          .eq('contest_id', contestId)
          .eq('status', 'approved')
          .order('likes_count', ascending: false);

      return (response as List)
          .map((json) => Submission.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load submissions: $e');
    }
  }

  Future<void> submitEntry({
    required String contestId,
    required String userId,
    required List<int> fileBytes,
    required String fileName,
    required String caption,
    required String mediaType,
  }) async {
    try {
      // Upload file to storage
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '$contestId/${timestamp}_$fileName';

      await _supabase.storage
          .from(SupabaseConfig.contestMediaBucket)
          .uploadBinary(filePath, Uint8List.fromList(fileBytes));

      // Get public URL
      final mediaUrl = _supabase.storage
          .from(SupabaseConfig.contestMediaBucket)
          .getPublicUrl(filePath);

      // Create submission
      await _supabase.from('submissions').insert({
        'contest_id': contestId,
        'user_id': userId,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'caption': caption,
        'status': 'approved',
      });
    } catch (e) {
      throw Exception('Failed to submit entry: $e');
    }
  }

  Future<void> addVote(String submissionId, String userId, String contestId) async {
    try {
      // Add vote
      await _supabase.from('votes').insert({
        'submission_id': submissionId,
        'user_id': userId,
        'contest_id': contestId,
      });

      // Increment likes count
      await _supabase.rpc('increment_likes', params: {
        'submission_id': submissionId,
      });

      // Update user votes used
      await _supabase.rpc('increment_user_votes', params: {
        'p_user_id': userId,
        'p_contest_id': contestId,
      });
    } catch (e) {
      throw Exception('Failed to add vote: $e');
    }
  }

  Future<void> removeVote(String submissionId, String userId, String contestId) async {
    try {
      // Remove vote
      await _supabase
          .from('votes')
          .delete()
          .eq('submission_id', submissionId)
          .eq('user_id', userId);

      // Decrement likes count
      await _supabase.rpc('decrement_likes', params: {
        'submission_id': submissionId,
      });

      // Update user votes used
      await _supabase.rpc('decrement_user_votes', params: {
        'p_user_id': userId,
        'p_contest_id': contestId,
      });
    } catch (e) {
      throw Exception('Failed to remove vote: $e');
    }
  }

  Future<int> getUserVotesUsed(String contestId, String userId) async {
    try {
      final response = await _supabase
          .from('user_contest_votes')
          .select('votes_used')
          .eq('contest_id', contestId)
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return 0;
      return response['votes_used'] as int? ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<List<Submission>> getTopSubmissions(String contestId, {int limit = 3}) async {
    try {
      final response = await _supabase
          .from('submissions')
          .select()
          .eq('contest_id', contestId)
          .eq('status', 'approved')
          .order('likes_count', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => Submission.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load top submissions: $e');
    }
  }
}

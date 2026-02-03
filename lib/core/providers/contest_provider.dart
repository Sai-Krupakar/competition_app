import 'package:flutter/foundation.dart';
import 'dart:io';

import '../models/contest_model.dart';
import '../models/submission_model.dart';
import '../services/contest_service.dart';

class ContestProvider with ChangeNotifier {
  final _contestService = ContestService();
  
  List<Contest> _contests = [];
  Map<String, List<Submission>> _submissions = {};
  Map<String, int> _userVotesUsed = {};
  bool _isLoading = false;
  String? _error;

  List<Contest> get contests => _contests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Contest> get activeContests => 
      _contests.where((c) => c.isActive).toList();
  
  List<Contest> get upcomingContests => 
      _contests.where((c) => c.isUpcoming).toList();
  
  List<Contest> get endedContests => 
      _contests.where((c) => c.isEnded).toList();

  List<Submission> getSubmissionsForContest(String contestId) {
    return _submissions[contestId] ?? [];
  }

  int? getUserVotesUsed(String contestId) {
    return _userVotesUsed[contestId];
  }

  Future<void> loadContests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _contests = await _contestService.getContests();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadSubmissions(String contestId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _submissions[contestId] = await _contestService.getSubmissions(contestId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> createContest({
    required String title,
    required String description,
    required String contestType,
    required DateTime startDate,
    required DateTime endDate,
    required String createdBy,
  }) async {
    try {
      await _contestService.createContest(
        title: title,
        description: description,
        contestType: contestType,
        startDate: startDate,
        endDate: endDate,
        createdBy: createdBy,
      );
      
      await loadContests();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> submitEntry({
    required String contestId,
    required String userId,
    required List<int> fileBytes,
    required String fileName,
    required String caption,
    required String mediaType,
  }) async {
    try {
      await _contestService.submitEntry(
        contestId: contestId,
        userId: userId,
        fileBytes: fileBytes,
        fileName: fileName,
        caption: caption,
        mediaType: mediaType,
      );
      
      await loadSubmissions(contestId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> toggleVote(
    String submissionId,
    String contestId,
    String userId,
  ) async {
    try {
      final submissions = _submissions[contestId] ?? [];
      final submission = submissions.firstWhere((s) => s.id == submissionId);

      if (submission.hasVoted) {
        // Remove vote
        await _contestService.removeVote(submissionId, userId, contestId);
        submission.hasVoted = false;
        submission.copyWith(likesCount: submission.likesCount - 1);
        _userVotesUsed[contestId] = (_userVotesUsed[contestId] ?? 1) - 1;
      } else {
        // Add vote
        await _contestService.addVote(submissionId, userId, contestId);
        submission.hasVoted = true;
        submission.copyWith(likesCount: submission.likesCount + 1);
        _userVotesUsed[contestId] = (_userVotesUsed[contestId] ?? 0) + 1;
      }

      notifyListeners();
      await loadSubmissions(contestId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> loadUserVotesUsed(String contestId, String userId) async {
    try {
      _userVotesUsed[contestId] = await _contestService.getUserVotesUsed(contestId, userId);
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }
}

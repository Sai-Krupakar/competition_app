import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/models/contest_model.dart';
import '../../../core/models/submission_model.dart';
import '../../../core/providers/contest_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/submission_card.dart';
import 'submission_upload_screen.dart';
import 'submission_fullscreen_viewer.dart';

class ContestDetailScreen extends StatefulWidget {
  final Contest contest;

  const ContestDetailScreen({super.key, required this.contest});

  @override
  State<ContestDetailScreen> createState() => _ContestDetailScreenState();
}

class _ContestDetailScreenState extends State<ContestDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadSubmissions();
  }

  Future<void> _loadSubmissions() async {
    await context.read<ContestProvider>().loadSubmissions(widget.contest.id);
  }

  Future<void> _handleVote(Submission submission) async {
    final contestProvider = context.read<ContestProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.currentUser == null) return;

    final error = await contestProvider.toggleVote(
      submission.id,
      widget.contest.id,
      authProvider.currentUser!.id,
    );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contestProvider = context.watch<ContestProvider>();
    final authProvider = context.watch<AuthProvider>();
    final submissions = contestProvider.getSubmissionsForContest(widget.contest.id);
    final userVotesUsed = contestProvider.getUserVotesUsed(widget.contest.id) ?? 0;
    final canVote = userVotesUsed < AppConstants.maxLikesPerContest;
    final hasSubmitted = submissions.any((s) => s.userId == authProvider.currentUser?.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contest.title),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSubmissions,
        child: contestProvider.isLoading && submissions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : submissions.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              'No submissions yet',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Be the first to submit!',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      // Header outside grid
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Submissions (${submissions.length})',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      // Grid of submissions
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 1,
                          ),
                          itemCount: submissions.length,
                          itemBuilder: (context, index) {
                            final submission = submissions[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SubmissionFullScreenViewer(
                                      submissions: submissions,
                                      initialIndex: index,
                                      canVote: canVote && widget.contest.status == AppConstants.statusActive,
                                      onVote: (sub) => _handleVote(sub),
                                    ),
                                  ),
                                );
                              },
                              child: SubmissionCard(
                                submission: submission,
                                canVote: canVote && widget.contest.status == AppConstants.statusActive,
                                onVote: () => _handleVote(submission),
                                isGridView: true,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
      floatingActionButton: widget.contest.status == AppConstants.statusActive && !hasSubmitted
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SubmissionUploadScreen(contest: widget.contest),
                  ),
                ).then((_) => _loadSubmissions());
              },
              icon: const Icon(Icons.add),
              label: const Text('Submit Entry'),
            )
          : null,
    );
  }
}

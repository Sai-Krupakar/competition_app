import 'package:flutter/material.dart';

import '../../../core/models/submission_model.dart';

class SubmissionFullScreenViewer extends StatefulWidget {
  final List<Submission> submissions;
  final int initialIndex;
  final bool canVote;
  final Function(Submission) onVote;

  const SubmissionFullScreenViewer({
    super.key,
    required this.submissions,
    required this.initialIndex,
    required this.canVote,
    required this.onVote,
  });

  @override
  State<SubmissionFullScreenViewer> createState() => _SubmissionFullScreenViewerState();
}

class _SubmissionFullScreenViewerState extends State<SubmissionFullScreenViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${widget.submissions.length}'),
      ),
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: _pageController,
        itemCount: widget.submissions.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final submission = widget.submissions[index];
          return Stack(
            children: [
              // Full screen image or video
              Center(
                child: submission.mediaType == 'photo'
                    ? InteractiveViewer(
                        child: Image.network(
                          submission.mediaUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.error,
                                color: Colors.white,
                                size: 64,
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        color: Colors.black,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_circle_outline,
                                size: 100,
                                color: Colors.white,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Video Playback',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),

              // Bottom info overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (submission.caption != null && submission.caption!.isNotEmpty) ...[
                        Text(
                          submission.caption!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.thumb_up,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${submission.likesCount} likes',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: widget.canVote || submission.hasVoted
                                ? () => widget.onVote(submission)
                                : null,
                            icon: Icon(
                              submission.hasVoted
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_outlined,
                            ),
                            color: submission.hasVoted
                                ? Theme.of(context).colorScheme.primary
                                : Colors.white,
                            iconSize: 28,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

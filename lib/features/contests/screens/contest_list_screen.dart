import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/contest_provider.dart';
import '../../../core/models/contest_model.dart';
import '../../../shared/widgets/contest_card.dart';
import '../../profile/screens/profile_screen.dart';
import 'contest_detail_screen.dart';

class ContestListScreen extends StatefulWidget {
  const ContestListScreen({super.key});

  @override
  State<ContestListScreen> createState() => _ContestListScreenState();
}

class _ContestListScreenState extends State<ContestListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadContests();
  }

  Future<void> _loadContests() async {
    await context.read<ContestProvider>().loadContests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Contest Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Ended'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadContests,
        child: Consumer<ContestProvider>(
          builder: (context, contestProvider, child) {
            if (contestProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (contestProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(contestProvider.error!),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadContests,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildContestList(contestProvider.activeContests),
                _buildContestList(contestProvider.upcomingContests),
                _buildContestList(contestProvider.endedContests),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContestList(List<Contest> contests) {
    if (contests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'No contests found',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: contests.length,
      itemBuilder: (context, index) {
        final contest = contests[index];
        return ContestCard(
          contest: contest,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ContestDetailScreen(contest: contest),
              ),
            );
          },
        );
      },
    );
  }
}

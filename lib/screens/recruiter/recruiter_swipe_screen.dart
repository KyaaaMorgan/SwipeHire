import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/swipe_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../candidate/match_popup.dart';

class RecruiterSwipeScreen extends StatefulWidget {
  final JobModel job;

  const RecruiterSwipeScreen({super.key, required this.job});

  @override
  State<RecruiterSwipeScreen> createState() => _RecruiterSwipeScreenState();
}

class _RecruiterSwipeScreenState extends State<RecruiterSwipeScreen> {
  final _swiperController = CardSwiperController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final auth = context.read<AuthProvider>();
    final swipe = context.read<SwipeProvider>();
    swipe.loadCandidatesForRecruiter(
        auth.currentUser!.id, widget.job.id);
  }

  Future<void> _handleSwipe(String candidateId, bool isLike) async {
    if (_isProcessing) return;
    _isProcessing = true;

    final auth = context.read<AuthProvider>();
    final swipe = context.read<SwipeProvider>();

    final match = await swipe.recruiterSwipeCandidate(
      recruiterId: auth.currentUser!.id,
      candidateId: candidateId,
      jobId: widget.job.id,
      isLike: isLike,
    );

    if (!mounted) {
      _isProcessing = false;
      return;
    }

    if (match != null) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => MatchPopup(match: match),
      );
      swipe.clearLatestMatch();
    }

    _isProcessing = false;
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final swipe = context.watch<SwipeProvider>();
    final candidates = swipe.availableCandidates;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              widget.job.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              widget.job.companyName,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: swipe.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary))
          : candidates.isEmpty
              ? _EmptyState()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.people_rounded,
                              size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            '${candidates.length} kandidat tersedia',
                            style: const TextStyle(
                                fontSize: 13, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: CardSwiper(
                          controller: _swiperController,
                          cardsCount: candidates.length,
                          numberOfCardsDisplayed:
                              candidates.length > 3 ? 3 : candidates.length,
                          backCardOffset: const Offset(0, 40),
                          scale: 0.92,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          onSwipe: (prev, current, direction) {
                            final candidate = candidates[prev];
                            if (direction == CardSwiperDirection.right) {
                              _handleSwipe(candidate.id, true);
                            } else if (direction ==
                                CardSwiperDirection.left) {
                              _handleSwipe(candidate.id, false);
                            }
                            return true;
                          },
                          cardBuilder: (context, index, _, __) {
                            if (index >= candidates.length) {
                              return const SizedBox();
                            }
                            return CandidateCard(
                                candidate: candidates[index],
                                job: widget.job);
                          },
                        ),
                      ),
                    ),
                    _SwipeButtons(
                      onDislike: () => _swiperController
                          .swipe(CardSwiperDirection.left),
                      onLike: () => _swiperController
                          .swipe(CardSwiperDirection.right),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
    );
  }
}

class CandidateCard extends StatelessWidget {
  final UserModel candidate;
  final JobModel job;

  const CandidateCard({
    super.key,
    required this.candidate,
    required this.job,
  });

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.instance;
    final profile = db.getProfile(candidate.id);
    final matchingSkills = profile != null
        ? profile.skills
            .where((s) => job.requiredSkills.contains(s))
            .toList()
        : <String>[];
    final matchPercent = job.requiredSkills.isEmpty
        ? 0
        : (matchingSkills.length / job.requiredSkills.length * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Header
            Container(
              height: 150,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Match percentage badge
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: matchPercent >= 70
                                ? AppTheme.success
                                : matchPercent >= 40
                                    ? AppTheme.warning
                                    : AppTheme.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$matchPercent% Match',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: matchPercent >= 70
                                  ? AppTheme.success
                                  : matchPercent >= 40
                                      ? AppTheme.warning
                                      : AppTheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Avatar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            candidate.name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF4FACFE),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    if (profile?.headline != null)
                      Text(
                        profile!.headline!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    if (profile?.location != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on_rounded,
                              size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            profile!.location!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (profile?.experienceLevel != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.trending_up_rounded,
                              size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            profile!.experienceLevel!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Matching skills first
                    if (matchingSkills.isNotEmpty) ...[
                      const Text(
                        '✅ Skill Cocok',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.success,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: matchingSkills
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.success.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: AppTheme.success
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    s,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.success,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Other skills
                    if (profile != null &&
                        profile.skills.isNotEmpty) ...[
                      const Text(
                        'Semua Skill',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: profile.skills
                            .take(8)
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.primary.withValues(alpha: 0.07),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    s,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],

                    if (profile?.githubUsername != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24292E).withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.code_rounded,
                                size: 16, color: Color(0xFF24292E)),
                            const SizedBox(width: 8),
                            Text(
                              'github.com/${profile!.githubUsername}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF24292E),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeButtons extends StatelessWidget {
  final VoidCallback onDislike;
  final VoidCallback onLike;

  const _SwipeButtons({required this.onDislike, required this.onLike});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionBtn(
          icon: Icons.close_rounded,
          color: AppTheme.swipeDislike,
          size: 56,
          label: 'Skip',
          onTap: onDislike,
        ),
        const SizedBox(width: 32),
        _ActionBtn(
          icon: Icons.favorite_rounded,
          color: AppTheme.swipeLike,
          size: 72,
          label: 'Tertarik',
          onTap: onLike,
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final String label;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.size,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(icon, color: color, size: size * 0.45),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.people_outline_rounded,
                  size: 52, color: AppTheme.primary),
            ),
            const SizedBox(height: 24),
            const Text(
              'Tidak Ada Kandidat',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Semua kandidat telah dilihat\natau belum ada yang mendaftar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Kembali'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(180, 48)),
            ),
          ],
        ),
      ),
    );
  }
}

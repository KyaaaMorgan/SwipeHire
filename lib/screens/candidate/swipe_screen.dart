import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/swipe_provider.dart';
import '../../utils/app_theme.dart';
import 'match_popup.dart';

class CandidateSwipeScreen extends StatefulWidget {
  const CandidateSwipeScreen({super.key});

  @override
  State<CandidateSwipeScreen> createState() => _CandidateSwipeScreenState();
}

class _CandidateSwipeScreenState extends State<CandidateSwipeScreen> {
  final _swiperController = CardSwiperController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadJobs());
  }

  void _loadJobs() {
    final auth = context.read<AuthProvider>();
    final swipe = context.read<SwipeProvider>();
    if (auth.currentUser != null) {
      swipe.loadJobsForCandidate(auth.currentUser!.id);
    }
  }

  Future<void> _handleSwipe(String jobId, bool isLike) async {
    if (_isProcessing) return;
    _isProcessing = true;

    final auth = context.read<AuthProvider>();
    final swipe = context.read<SwipeProvider>();

    final match = await swipe.candidateSwipeJob(
      candidateId: auth.currentUser!.id,
      jobId: jobId,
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
    final jobs = swipe.availableJobs;

    if (swipe.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    if (jobs.isEmpty) {
      return _EmptyState(onRefresh: _loadJobs);
    }

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: CardSwiper(
              controller: _swiperController,
              cardsCount: jobs.length,
              numberOfCardsDisplayed: jobs.length > 3 ? 3 : jobs.length,
              backCardOffset: const Offset(0, 40),
              scale: 0.92,
              padding: const EdgeInsets.symmetric(vertical: 24),
              onSwipe: (prev, current, direction) {
                final job = jobs[prev];
                if (direction == CardSwiperDirection.right) {
                  _handleSwipe(job.id, true);
                } else if (direction == CardSwiperDirection.left) {
                  _handleSwipe(job.id, false);
                }
                return true;
              },
              cardBuilder: (context, index, _, __) {
                if (index >= jobs.length) return const SizedBox();
                return JobCard(job: jobs[index]);
              },
            ),
          ),
        ),
        _SwipeButtons(
          onDislike: () => _swiperController.swipe(CardSwiperDirection.left),
          onLike: () => _swiperController.swipe(CardSwiperDirection.right),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class JobCard extends StatefulWidget {
  final JobModel job;

  const JobCard({super.key, required this.job});

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final companyColors = _getCompanyColor(job.companyName);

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header gradient
            Container(
              height: 160,
              decoration: BoxDecoration(gradient: companyColors),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _PatternPainter()),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Company logo placeholder
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                              )
                            ],
                          ),
                          child: Center(
                            child: Text(
                              job.companyName[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                job.jobType,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (job.experienceLevel != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  job.experienceLevel!.split(' ')[0],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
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
                      job.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.companyName,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (job.location != null) ...[
                          const Icon(Icons.location_on_rounded,
                              size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              job.location!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (job.salaryRange != null) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.attach_money_rounded,
                              size: 14, color: AppTheme.accent),
                          Text(
                            job.salaryRange!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: job.requiredSkills
                          .take(5)
                          .map((s) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: AppTheme.primary.withValues(alpha: 0.2)),
                                ),
                                child: Text(
                                  s,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Row(
                        children: [
                          const Text(
                            'Deskripsi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _expanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    if (_expanded) ...[
                      const SizedBox(height: 8),
                      Text(
                        job.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                          height: 1.6,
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

  LinearGradient _getCompanyColor(String companyName) {
    final gradients = [
      const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF9C95FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
      const LinearGradient(
          colors: [Color(0xFFFF6584), Color(0xFFFF8FAA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
      const LinearGradient(
          colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
      const LinearGradient(
          colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
      const LinearGradient(
          colors: [Color(0xFFF093FB), Color(0xFFF5576C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
    ];
    return gradients[companyName.hashCode.abs() % gradients.length];
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.85, -20), 80, paint);
    canvas.drawCircle(Offset(size.width * 0.1, size.height + 20), 60, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
        _SwipeButton(
          icon: Icons.close_rounded,
          color: AppTheme.swipeDislike,
          size: 56,
          onTap: onDislike,
        ),
        const SizedBox(width: 24),
        _SwipeButton(
          icon: Icons.favorite_rounded,
          color: AppTheme.swipeLike,
          size: 72,
          onTap: onLike,
        ),
        const SizedBox(width: 24),
        _SwipeButton(
          icon: Icons.star_rounded,
          color: AppTheme.warning,
          size: 56,
          onTap: onLike, // super like = like
        ),
      ],
    );
  }
}

class _SwipeButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  const _SwipeButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.work_off_rounded,
              size: 60,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tidak Ada Lowongan',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kamu sudah melihat semua lowongan\nyang tersedia untuk saat ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Muat Ulang'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(180, 48),
            ),
          ),
        ],
      ),
    );
  }
}

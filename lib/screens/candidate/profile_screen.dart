import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/skill_selector.dart';

class CandidateProfileScreen extends StatefulWidget {
  const CandidateProfileScreen({super.key});

  @override
  State<CandidateProfileScreen> createState() =>
      _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _headlineCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _portfolioCtrl = TextEditingController();
  List<String> _selectedSkills = [];
  String? _selectedExpLevel;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  void _loadProfile() {
    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();
    if (auth.currentUser != null) {
      profile.loadProfile(auth.currentUser!.id);
      _populateFields();
    }
  }

  void _populateFields() {
    final p = context.read<ProfileProvider>().profile;
    if (p != null) {
      _headlineCtrl.text = p.headline ?? '';
      _bioCtrl.text = p.bio ?? '';
      _githubCtrl.text = p.githubUsername ?? '';
      _locationCtrl.text = p.location ?? '';
      _experienceCtrl.text = p.experience ?? '';
      _portfolioCtrl.text = p.portfolioUrl ?? '';
      setState(() {
        _selectedSkills = List.from(p.skills);
        _selectedExpLevel = p.experienceLevel;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final profileProv = context.read<ProfileProvider>();

    final success = await profileProv.saveProfile(
      userId: auth.currentUser!.id,
      headline: _headlineCtrl.text.trim(),
      skills: _selectedSkills,
      experience: _experienceCtrl.text.trim(),
      githubUsername: _githubCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      portfolioUrl: _portfolioCtrl.text.trim(),
      experienceLevel: _selectedExpLevel,
    );

    if (!mounted) return;
    if (success) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil disimpan!'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _headlineCtrl.dispose();
    _bioCtrl.dispose();
    _githubCtrl.dispose();
    _locationCtrl.dispose();
    _experienceCtrl.dispose();
    _portfolioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Profil Saya',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              _isEditing
                                  ? Icons.close_rounded
                                  : Icons.edit_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              if (_isEditing) _populateFields();
                              setState(() => _isEditing = !_isEditing);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.5), width: 3),
                        ),
                        child: Center(
                          child: Text(
                            user?.name.isNotEmpty == true
                                ? user!.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.name ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Profile Card
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionTitle('Informasi Dasar'),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _headlineCtrl,
                                label: 'Headline',
                                hint: 'Flutter Developer | 2 Years Experience',
                                prefixIcon: Icons.badge_outlined,
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _bioCtrl,
                                label: 'Bio',
                                hint: 'Ceritakan tentang dirimu...',
                                maxLines: 3,
                                prefixIcon: Icons.info_outlined,
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _locationCtrl,
                                label: 'Lokasi',
                                hint: 'Jakarta, Indonesia',
                                prefixIcon: Icons.location_on_outlined,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionTitle('Pengalaman'),
                              const SizedBox(height: 16),
                              InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Level Pengalaman',
                                  prefixIcon: Icon(Icons.trending_up_rounded,
                                      color: AppTheme.textSecondary, size: 20),
                                ),
                                child: DropdownButton<String>(
                                  value: _selectedExpLevel,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  isDense: true,
                                  hint: const Text('Pilih level',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondary)),
                                  items: const [
                                    'Entry Level (0-1 years)',
                                    'Junior (1-3 years)',
                                    'Mid-Level (3-5 years)',
                                    'Senior (5+ years)',
                                    'Lead / Manager',
                                  ]
                                      .map((e) => DropdownMenuItem<String>(
                                          value: e,
                                          child: Text(e,
                                              style: const TextStyle(
                                                  fontSize: 13))))
                                      .toList(),
                                  onChanged: _isEditing
                                      ? (v) =>
                                          setState(() => _selectedExpLevel = v)
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _experienceCtrl,
                                label: 'Deskripsi Pengalaman',
                                hint: 'Ceritakan pengalaman kerjamu...',
                                maxLines: 3,
                                prefixIcon: Icons.work_outline_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionTitle('Skills'),
                              const SizedBox(height: 16),
                              if (_isEditing)
                                SkillSelector(
                                  selectedSkills: _selectedSkills,
                                  onChanged: (s) =>
                                      setState(() => _selectedSkills = s),
                                  maxSkills: 10,
                                )
                              else
                                _selectedSkills.isEmpty
                                    ? const Text(
                                        'Belum ada skill ditambahkan',
                                        style: TextStyle(
                                            color: AppTheme.textSecondary),
                                      )
                                    : Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: _selectedSkills
                                            .map((s) => Chip(label: Text(s)))
                                            .toList(),
                                      ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionTitle('Portfolio & Links'),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _githubCtrl,
                                label: 'GitHub Username',
                                hint: 'johndoe',
                                prefixIcon: Icons.code_rounded,
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _portfolioCtrl,
                                label: 'Portfolio URL',
                                hint: 'https://yourportfolio.com',
                                keyboardType: TextInputType.url,
                                prefixIcon: Icons.link_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_isEditing) ...[
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: profile.isLoading ? null : _saveProfile,
                          child: profile.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Simpan Profil'),
                        ),
                      ],
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final auth = context.read<AuthProvider>();
                          await auth.logout();
                          if (!context.mounted) return;
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Keluar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.error,
                          side: const BorderSide(color: AppTheme.error),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

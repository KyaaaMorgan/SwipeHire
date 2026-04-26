import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/skill_selector.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();
  List<String> _selectedSkills = [];
  String _jobType = 'Full-time';
  String? _experienceLevel;

  @override
  void initState() {
    super.initState();
    // Pre-fill company name from user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) _companyCtrl.text = user.name;
    });
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 1 skill yang dibutuhkan'),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final jobProv = context.read<JobProvider>();

    final success = await jobProv.createJob(
      recruiterId: auth.currentUser!.id,
      companyName: _companyCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      requiredSkills: _selectedSkills,
      location: _locationCtrl.text.trim().isEmpty
          ? null
          : _locationCtrl.text.trim(),
      salaryRange: _salaryCtrl.text.trim().isEmpty
          ? null
          : _salaryCtrl.text.trim(),
      jobType: _jobType,
      experienceLevel: _experienceLevel,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lowongan berhasil dibuat! 🎉'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(jobProv.error ?? 'Gagal membuat lowongan'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProv = context.watch<JobProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Buat Lowongan Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: jobProv.isLoading ? null : _submit,
              child: jobProv.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text(
                      'Simpan',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Section(
                title: 'Informasi Perusahaan',
                child: Column(
                  children: [
                    AppTextField(
                      controller: _companyCtrl,
                      label: 'Nama Perusahaan',
                      hint: 'PT. Contoh Indonesia',
                      prefixIcon: Icons.business_rounded,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Nama perusahaan wajib diisi'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Detail Pekerjaan',
                child: Column(
                  children: [
                    AppTextField(
                      controller: _titleCtrl,
                      label: 'Judul Pekerjaan',
                      hint: 'Flutter Developer',
                      prefixIcon: Icons.work_outline_rounded,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Judul pekerjaan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _descCtrl,
                      label: 'Deskripsi Pekerjaan',
                      hint:
                          'Jelaskan tanggung jawab, kualifikasi, dan benefit...',
                      maxLines: 6,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Deskripsi wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _jobType,
                      decoration: const InputDecoration(
                        labelText: 'Tipe Pekerjaan',
                        prefixIcon: Icon(Icons.schedule_rounded,
                            color: AppTheme.textSecondary, size: 20),
                      ),
                      items: const [
                        'Full-time',
                        'Part-time',
                        'Contract',
                        'Freelance',
                        'Internship',
                        'Remote'
                      ]
                          .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e,
                                  style: const TextStyle(fontSize: 14))))
                          .toList(),
                      onChanged: (v) => setState(() => _jobType = v!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _experienceLevel,
                      decoration: const InputDecoration(
                        labelText: 'Level Pengalaman (opsional)',
                        prefixIcon: Icon(Icons.trending_up_rounded,
                            color: AppTheme.textSecondary, size: 20),
                      ),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Semua Level')),
                        ...const [
                          'Entry Level (0-1 years)',
                          'Junior (1-3 years)',
                          'Mid-Level (3-5 years)',
                          'Senior (5+ years)',
                          'Lead / Manager',
                        ].map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e,
                                style: const TextStyle(fontSize: 13))))
                      ],
                      onChanged: (v) =>
                          setState(() => _experienceLevel = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Lokasi & Gaji',
                child: Column(
                  children: [
                    AppTextField(
                      controller: _locationCtrl,
                      label: 'Lokasi (opsional)',
                      hint: 'Jakarta, Indonesia',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _salaryCtrl,
                      label: 'Range Gaji (opsional)',
                      hint: 'Rp 10M - 20M / bulan',
                      prefixIcon: Icons.attach_money_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Skill yang Dibutuhkan',
                child: SkillSelector(
                  selectedSkills: _selectedSkills,
                  onChanged: (s) => setState(() => _selectedSkills = s),
                  maxSkills: 8,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: jobProv.isLoading ? null : _submit,
                child: jobProv.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Publikasikan Lowongan'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

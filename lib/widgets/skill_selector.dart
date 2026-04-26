import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class SkillSelector extends StatefulWidget {
  final List<String> selectedSkills;
  final void Function(List<String>) onChanged;
  final int? maxSkills;

  const SkillSelector({
    super.key,
    required this.selectedSkills,
    required this.onChanged,
    this.maxSkills,
  });

  @override
  State<SkillSelector> createState() => _SkillSelectorState();
}

class _SkillSelectorState extends State<SkillSelector> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  List<String> get _filteredSkills {
    const all = AppConstants.predefinedSkills;
    if (_query.isEmpty) return all;
    return all
        .where((s) => s.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggle(String skill) {
    final current = List<String>.from(widget.selectedSkills);
    if (current.contains(skill)) {
      current.remove(skill);
    } else {
      if (widget.maxSkills != null && current.length >= widget.maxSkills!) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Maksimal ${widget.maxSkills} skill'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      current.add(skill);
    }
    widget.onChanged(current);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.selectedSkills.isNotEmpty) ...[
          const Text(
            'Skill Terpilih:',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.selectedSkills
                .map((s) => Chip(
                      label: Text(s),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _toggle(s),
                      backgroundColor: AppTheme.primary,
                      labelStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                      deleteIconColor: Colors.white,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Cari skill...',
            prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textSecondary),
            filled: true,
            fillColor: Color(0xFFF3F4F6),
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _filteredSkills
              .map((s) => FilterChip(
                    label: Text(s),
                    selected: widget.selectedSkills.contains(s),
                    onSelected: (_) => _toggle(s),
                    selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: widget.selectedSkills.contains(s)
                          ? AppTheme.primary
                          : AppTheme.textPrimary,
                    ),
                    side: BorderSide(
                      color: widget.selectedSkills.contains(s)
                          ? AppTheme.primary
                          : AppTheme.divider,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// Re-export for convenience
class AppConstants {
  static const List<String> predefinedSkills = [
    'Flutter', 'Dart', 'React', 'Vue.js', 'Angular',
    'Node.js', 'Python', 'Java', 'Kotlin', 'Swift',
    'JavaScript', 'TypeScript', 'Go', 'Rust', 'C++',
    'UI/UX Design', 'Figma', 'Adobe XD', 'Photoshop',
    'DevOps', 'Docker', 'Kubernetes', 'AWS', 'GCP', 'Azure',
    'Machine Learning', 'AI', 'Data Science', 'SQL', 'MongoDB',
    'PostgreSQL', 'MySQL', 'Redis', 'GraphQL', 'REST API',
    'Git', 'CI/CD', 'Agile', 'Scrum', 'Product Management',
    'Marketing', 'SEO', 'Content Writing', 'Business Analysis',
    'Spark', 'Airflow', 'Terraform', 'Prototyping',
  ];
}

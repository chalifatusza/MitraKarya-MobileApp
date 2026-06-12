import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';

class PostProjectScreen extends StatefulWidget {
  const PostProjectScreen({super.key});

  @override
  State<PostProjectScreen> createState() => _PostProjectScreenState();
}

class _PostProjectScreenState extends State<PostProjectScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetMinController = TextEditingController();
  final _budgetMaxController = TextEditingController();
  String _selectedCategory = '';
  DateTime _deadline = DateTime.now().add(Duration(days: 14));
  List<String> _selectedSkills = [];
  int _currentStep = 0;

  // Milestone management
  final List<Map<String, String>> _milestones = [];
  final _mileTitleCtrl = TextEditingController();
  final _mileDescCtrl = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _mileTitleCtrl.dispose();
    _mileDescCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Posting Proyek', style: AppTextStyles.h4),
        leading: IconButton(
          icon: Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Progress Steps
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: Colors.white,
            child: Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: i <= _currentStep ? AppColors.primaryAccent : AppColors.divider,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: i < _currentStep
                                    ? Icon(Icons.check, color: Colors.white, size: 18)
                                    : Text('${i + 1}', style: TextStyle(
                                        color: i <= _currentStep ? Colors.white : AppColors.textTertiary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      )),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              ['Detail', 'Budget', 'Skills', 'Milestone'][i],
                              style: AppTextStyles.caption.copyWith(
                                color: i <= _currentStep ? AppColors.primaryAccent : AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < 3)
                        Expanded(
                          child: Container(
                            height: 2,
                            margin: EdgeInsets.only(bottom: 16),
                            color: i < _currentStep ? AppColors.primaryAccent : AppColors.divider,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                child: _buildStep(_currentStep),
              ),
            ),
          ),
          // Bottom Actions
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -5)),
              ],
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentStep--),
                      child: Text('Kembali'),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GradientButton(
                    text: _currentStep < 3 ? 'Lanjutkan' : 'Posting Proyek',
                    icon: _currentStep < 3 ? Icons.arrow_forward_rounded : Icons.send_rounded,
                    onPressed: () {
                      if (_currentStep < 3) {
                        setState(() => _currentStep++);
                      } else {
                        _submitProject();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int step) {
    switch (step) {
      case 0:
        return _buildDetailStep();
      case 1:
        return _buildBudgetStep();
      case 2:
        return _buildSkillsStep();
      case 3:
        return _buildMilestoneStep();
      default:
        return SizedBox();
    }
  }

  Widget _buildDetailStep() {
    return Column(
      key: ValueKey('step_0'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detail Proyek', style: AppTextStyles.h3),
        SizedBox(height: 4),
        Text('Jelaskan proyek yang Anda butuhkan', style: AppTextStyles.bodySmall),
        SizedBox(height: 20),
        _buildFormField('Judul Proyek', _titleController, Icons.title_rounded, hint: 'Contoh: Desain Logo dan Brand Identity'),
        // Category
        Text('Kategori', style: AppTextStyles.labelLarge),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedCategory.isEmpty ? null : _selectedCategory,
            hint: Text('Pilih Kategori Proyek'),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.category_outlined),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
            items: AppConstants.projectCategories.map((c) {
              return DropdownMenuItem(value: c, child: Text(c));
            }).toList(),
            onChanged: (v) => setState(() => _selectedCategory = v ?? ''),
          ),
        ),
        SizedBox(height: 16),
        _buildFormField('Deskripsi', _descController, Icons.description_outlined, maxLines: 5, hint: 'Jelaskan detail proyek, requirements, dan ekspektasi hasil...'),
      ],
    );
  }

  Widget _buildBudgetStep() {
    return Column(
      key: ValueKey('step_1'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Budget & Deadline', style: AppTextStyles.h3),
        SizedBox(height: 4),
        Text('Tentukan budget dan batas waktu proyek', style: AppTextStyles.bodySmall),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _buildFormField('Budget Min (Rp)', _budgetMinController, Icons.attach_money_rounded, keyboardType: TextInputType.number)),
            SizedBox(width: 12),
            Expanded(child: _buildFormField('Budget Max (Rp)', _budgetMaxController, Icons.attach_money_rounded, keyboardType: TextInputType.number)),
          ],
        ),
        Text('Deadline', style: AppTextStyles.labelLarge),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _deadline,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(Duration(days: 365)),
            );
            if (date != null) setState(() => _deadline = date);
          },
          child: Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, color: AppColors.textTertiary, size: 20),
                SizedBox(width: 12),
                Text(
                  '${_deadline.day}/${_deadline.month}/${_deadline.year}',
                  style: AppTextStyles.bodyMedium,
                ),
                Spacer(),
                Icon(Icons.edit_outlined, color: AppColors.primaryAccent, size: 18),
              ],
            ),
          ),
        ),
        SizedBox(height: 24),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.infoLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Budget yang kompetitif akan menarik lebih banyak talenta berkualitas',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsStep() {
    return Column(
      key: ValueKey('step_2'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Skill yang Dibutuhkan', style: AppTextStyles.h3),
        SizedBox(height: 4),
        Text('Pilih skill yang dibutuhkan untuk proyek ini', style: AppTextStyles.bodySmall),
        SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.skills.map((skill) {
            final isSelected = _selectedSkills.contains(skill);
            return CategoryChip(
              label: skill,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedSkills.remove(skill);
                  } else {
                    _selectedSkills.add(skill);
                  }
                });
              },
            );
          }).toList(),
        ),
        SizedBox(height: 24),
        if (_selectedSkills.isNotEmpty) ...[
          Text('Skill Terpilih:', style: AppTextStyles.labelLarge),
          SizedBox(height: 8),
          ...(_selectedSkills.map((s) => Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                SizedBox(width: 8),
                Text(s, style: AppTextStyles.bodyMedium),
              ],
            ),
          ))),
        ],
        SizedBox(height: 24),
        // Preview Card
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ringkasan Proyek', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14)),
              SizedBox(height: 8),
              if (_titleController.text.isNotEmpty)
                Text(_titleController.text, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
              if (_selectedCategory.isNotEmpty)
                Text('Kategori: $_selectedCategory', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
              Text('${_selectedSkills.length} skill dibutuhkan', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMilestoneStep() {
    return Column(
      key: ValueKey('step_3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Milestone Proyek', style: AppTextStyles.h3),
        SizedBox(height: 4),
        Text('Tentukan tahapan pekerjaan proyek ini', style: AppTextStyles.bodySmall),
        SizedBox(height: 20),

        // Add milestone form
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Milestone', style: AppTextStyles.labelLarge),
              SizedBox(height: 12),
              TextFormField(
                controller: _mileTitleCtrl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Contoh: Riset & Analisis',
                  prefixIcon: Icon(Icons.flag_outlined, size: 20),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  labelText: 'Judul Milestone',
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _mileDescCtrl,
                maxLines: 2,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Deskripsi singkat (opsional)',
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  labelText: 'Deskripsi',
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (_mileTitleCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Judul milestone wajib diisi'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
                      );
                      return;
                    }
                    setState(() {
                      _milestones.add({
                        'title': _mileTitleCtrl.text.trim(),
                        'description': _mileDescCtrl.text.trim(),
                      });
                      _mileTitleCtrl.clear();
                      _mileDescCtrl.clear();
                    });
                  },
                  icon: Icon(Icons.add_rounded),
                  label: Text('Tambah'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryAccent,
                    side: BorderSide(color: AppColors.primaryAccent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),

        // Milestone list
        if (_milestones.isNotEmpty) ...[
          Text('Daftar Milestone (${_milestones.length})', style: AppTextStyles.labelLarge),
          SizedBox(height: 10),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _milestones.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _milestones.removeAt(oldIndex);
                _milestones.insert(newIndex, item);
              });
            },
            itemBuilder: (_, i) {
              final m = _milestones[i];
              return Container(
                key: ValueKey('ms_$i'),
                margin: EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                      child: Center(child: Text('${i + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['title']!, style: AppTextStyles.labelMedium),
                          if (m['description']!.isNotEmpty)
                            Text(m['description']!, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: AppColors.error),
                      onPressed: () => setState(() => _milestones.removeAt(i)),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(4),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.drag_handle_rounded, size: 20, color: AppColors.textTertiary),
                  ],
                ),
              );
            },
          ),
        ] else ...[
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Milestone membantu memantau progress proyek. Tambahkan minimal 1 milestone.',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
        ],

        SizedBox(height: 24),
        // Preview Card
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ringkasan Proyek', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14)),
              SizedBox(height: 8),
              if (_titleController.text.isNotEmpty)
                Text(_titleController.text, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
              if (_selectedCategory.isNotEmpty)
                Text('Kategori: $_selectedCategory', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
              Text('${_selectedSkills.length} skill dibutuhkan', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
              Text('${_milestones.length} milestone', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? hint,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelLarge),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: AppTextStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: maxLines > 1 ? null : Icon(icon, size: 20),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitProject() async {
    // Validation
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Judul proyek wajib diisi'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilih kategori proyek'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deskripsi proyek wajib diisi'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
    );

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final dp = Provider.of<DataProvider>(context, listen: false);
      final budgetMin = double.tryParse(_budgetMinController.text) ?? 0;
      final budgetMax = double.tryParse(_budgetMaxController.text) ?? budgetMin;

      await dp.createProject({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'category': _selectedCategory,
        'umkm_id': auth.userId ?? '',
        'umkm_name': auth.userProfile?['businessName'] ?? auth.userProfile?['name'] ?? 'UMKM',
        'budget_min': budgetMin,
        'budget_max': budgetMax,
        'deadline': _deadline.toIso8601String(),
        'required_skills': _selectedSkills,
        'status': 'open',
        'location': auth.userProfile?['address'] ?? '',
        'milestones': _milestones,
      });

      if (mounted) Navigator.pop(context); // dismiss loading
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Proyek berhasil diposting! 🎉'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // dismiss loading
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal posting proyek: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}

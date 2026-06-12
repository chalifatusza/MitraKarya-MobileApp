import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/user_model.dart';
import '../../../shared/widgets/shared_widgets.dart';

class RegisterFormScreen extends StatefulWidget {
  const RegisterFormScreen({super.key});

  @override
  State<RegisterFormScreen> createState() => _RegisterFormScreenState();
}

class _RegisterFormScreenState extends State<RegisterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // UMKM fields
  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedCategory = '';

  // Mahasiswa fields
  final _universityController = TextEditingController();
  final _majorController = TextEditingController();
  int _selectedSemester = 1;
  List<String> _selectedSkills = [];

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _universityController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ModalRoute.of(context)?.settings.arguments as UserRole? ?? UserRole.masyarakat;

    String roleTitle;
    IconData roleIcon;
    Color roleColor;

    switch (role) {
      case UserRole.umkm:
        roleTitle = 'Daftar UMKM';
        roleIcon = Icons.store_rounded;
        roleColor = AppColors.primaryDarkest;
        break;
      case UserRole.mahasiswa:
        roleTitle = 'Daftar Mahasiswa';
        roleIcon = Icons.school_rounded;
        roleColor = AppColors.primaryDark;
        break;
      case UserRole.masyarakat:
        roleTitle = 'Daftar Masyarakat';
        roleIcon = Icons.people_rounded;
        roleColor = AppColors.primaryAccent;
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: roleColor,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                    ),
                  ),
                  SizedBox(width: 16),
                  Icon(roleIcon, color: Colors.white, size: 24),
                  SizedBox(width: 10),
                  Text(
                    roleTitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Form Content
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8),
                        Text('Informasi Dasar', style: AppTextStyles.h4),
                        SizedBox(height: 16),
                        _buildTextField('Nama Lengkap', _nameController, Icons.person_outlined),
                        _buildTextField('Email', _emailController, Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                        _buildTextField('Nomor HP', _phoneController, Icons.phone_outlined, keyboardType: TextInputType.phone),
                        _buildPasswordField('Password', _passwordController, _obscurePassword, (v) => setState(() => _obscurePassword = v)),
                        _buildPasswordField('Konfirmasi Password', _confirmPasswordController, _obscureConfirm, (v) => setState(() => _obscureConfirm = v)),
                        SizedBox(height: 16),

                        // Role-specific fields
                        if (role == UserRole.umkm) ..._buildUmkmFields(),
                        if (role == UserRole.mahasiswa) ..._buildMahasiswaFields(),
                        if (role == UserRole.masyarakat) ..._buildMasyarakatFields(),

                        SizedBox(height: 16),
                        // Terms
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: _agreeTerms,
                              onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                              activeColor: AppColors.primaryAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: RichText(
                                  text: TextSpan(
                                    style: AppTextStyles.bodySmall,
                                    children: [
                                      TextSpan(text: 'Saya setuju dengan '),
                                      TextSpan(
                                        text: 'Syarat & Ketentuan',
                                        style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.w600),
                                      ),
                                      TextSpan(text: ' dan '),
                                      TextSpan(
                                        text: 'Kebijakan Privasi',
                                        style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Consumer<AuthProvider>(
                          builder: (context, auth, _) {
                            return GradientButton(
                              text: 'DAFTAR SEKARANG',
                              onPressed: () => _handleRegister(role),
                              isLoading: auth.isLoading,
                            );
                          },
                        ),
                        SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildUmkmFields() {
    return [
      Text('Informasi Bisnis', style: AppTextStyles.h4),
      SizedBox(height: 16),
      _buildTextField('Nama Usaha', _businessNameController, Icons.business_outlined),
      _buildTextField('Deskripsi Usaha', _descriptionController, Icons.description_outlined, maxLines: 3),
      _buildTextField('Alamat Usaha', _addressController, Icons.location_on_outlined, maxLines: 2),
      Container(
        margin: EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: DropdownButtonFormField<String>(
          value: _selectedCategory.isEmpty ? null : _selectedCategory,
          hint: Text('Pilih Kategori Usaha', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary)),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.category_outlined, color: AppColors.textTertiary),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
          items: AppConstants.umkmCategories.map((cat) {
            return DropdownMenuItem(value: cat, child: Text(cat, style: AppTextStyles.bodyMedium));
          }).toList(),
          onChanged: (v) => setState(() => _selectedCategory = v ?? ''),
        ),
      ),
    ];
  }

  List<Widget> _buildMahasiswaFields() {
    return [
      Text('Informasi Akademik', style: AppTextStyles.h4),
      SizedBox(height: 16),
      _buildTextField('Universitas', _universityController, Icons.account_balance_outlined),
      _buildTextField('Program Studi', _majorController, Icons.book_outlined),
      Container(
        margin: EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: DropdownButtonFormField<int>(
          value: _selectedSemester,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.calendar_today_outlined, color: AppColors.textTertiary),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
          items: List.generate(14, (i) => i + 1).map((sem) {
            return DropdownMenuItem(
              value: sem,
              child: Text('Semester $sem', style: AppTextStyles.bodyMedium),
            );
          }).toList(),
          onChanged: (v) => setState(() => _selectedSemester = v ?? 1),
        ),
      ),
      Text('Keahlian', style: AppTextStyles.labelLarge),
      SizedBox(height: 8),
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
      SizedBox(height: 16),
    ];
  }

  List<Widget> _buildMasyarakatFields() {
    return [
      Text('Informasi Tambahan', style: AppTextStyles.h4),
      SizedBox(height: 16),
      _buildTextField('Alamat', _addressController, Icons.location_on_outlined, maxLines: 2),
    ];
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: AppTextStyles.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primaryAccent, width: 2),
          ),
        ),
        validator: (v) => (v == null || v.isEmpty) ? 'Field ini wajib diisi' : null,
      ),
    );
  }

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool obscure,
    ValueChanged<bool> onToggle,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        style: AppTextStyles.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.lock_outlined, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20,
            ),
            onPressed: () => onToggle(!obscure),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primaryAccent, width: 2),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Field ini wajib diisi';
          if (v.length < 6) return 'Minimal 6 karakter';
          return null;
        },
      ),
    );
  }

  void _handleRegister(UserRole role) async {
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Silakan setujui syarat & ketentuan'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password tidak cocok'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Build profile data based on role
    Map<String, dynamic> profileData = {
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    switch (role) {
      case UserRole.umkm:
        profileData.addAll({
          'businessName': _businessNameController.text.trim(),
          'description': _descriptionController.text.trim(),
          'address': _addressController.text.trim(),
          'category': _selectedCategory,
        });
        break;
      case UserRole.mahasiswa:
        profileData.addAll({
          'university': _universityController.text.trim(),
          'major': _majorController.text.trim(),
          'semester': _selectedSemester,
          'skills': _selectedSkills,
        });
        break;
      case UserRole.masyarakat:
        profileData.addAll({
          'address': _addressController.text.trim(),
        });
        break;
    }

    final success = await auth.register(
      email: _emailController.text.trim(),
      password: password,
      role: role,
      profileData: profileData,
    );

    if (success && mounted) {
      switch (role) {
        case UserRole.umkm:
          Navigator.of(context).pushNamedAndRemoveUntil(AppConstants.umkmHomeRoute, (r) => false);
          break;
        case UserRole.mahasiswa:
          Navigator.of(context).pushNamedAndRemoveUntil(AppConstants.mahasiswaHomeRoute, (r) => false);
          break;
        case UserRole.masyarakat:
          Navigator.of(context).pushNamedAndRemoveUntil(AppConstants.masyarakatHomeRoute, (r) => false);
          break;
      }
    } else if (mounted && auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
}

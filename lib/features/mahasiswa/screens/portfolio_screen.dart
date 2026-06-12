import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final dp = Provider.of<DataProvider>(context);
    final userId = auth.userId ?? '';

    // Portfolio = completed projects where this mahasiswa was assigned
    final myCompletedProjects = dp.completedProjects.where(
      (p) => p.mahasiswaId == userId,
    ).toList();

    // Build portfolio items from completed projects
    final portfolioItems = myCompletedProjects.map((p) {
      // Get average rating from reviews for this project
      final projectReviews = dp.reviews.where((r) => r.projectId == p.id).toList();
      final avgRating = projectReviews.isNotEmpty
          ? projectReviews.map((r) => r.rating).reduce((a, b) => a + b) / projectReviews.length
          : 0.0;
      return {
        'title': p.title,
        'description': p.description,
        'umkmName': p.umkmName,
        'category': p.category,
        'skills': p.requiredSkills,
        'rating': avgRating,
        'completedAt': p.deadline,
      };
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Portfolio', style: AppTextStyles.h3),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded, color: AppColors.textSecondary),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: portfolioItems.isEmpty
          ? EmptyStateWidget(
              icon: Icons.work_outline_rounded,
              title: 'Portfolio Kosong',
              subtitle: 'Selesaikan proyek untuk menambah portfolio Anda secara otomatis',
            )
          : Column(
              children: [
                // Summary
                Container(
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummary('Total Proyek', '${portfolioItems.length}'),
                      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2)),
                      _buildSummary('Rating Rata-rata', _avgRating(portfolioItems)),
                      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2)),
                      _buildSummary('Skills', '${_allSkills(portfolioItems).length}'),
                    ],
                  ),
                ),
                // List / Grid
                Expanded(
                  child: _isGridView ? _buildGridView(portfolioItems) : _buildListView(portfolioItems),
                ),
              ],
            ),
    );
  }

  Widget _buildSummary(String label, String value) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
      ],
    );
  }

  String _avgRating(List<Map<String, dynamic>> items) {
    final rated = items.where((p) => (p['rating'] as double) > 0);
    if (rated.isEmpty) return '-';
    final avg = rated.map((p) => p['rating'] as double).reduce((a, b) => a + b) / rated.length;
    return avg.toStringAsFixed(1);
  }

  Set<String> _allSkills(List<Map<String, dynamic>> items) {
    final skills = <String>{};
    for (final item in items) {
      skills.addAll((item['skills'] as List<String>));
    }
    return skills;
  }

  Widget _buildListView(List<Map<String, dynamic>> items) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildPortfolioCard(items[index]),
    );
  }

  Widget _buildGridView(List<Map<String, dynamic>> items) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 80),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildPortfolioGridCard(items[index]),
    );
  }

  Widget _buildPortfolioCard(Map<String, dynamic> item) {
    final rating = item['rating'] as double;
    final date = item['completedAt'] as DateTime;
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item['title'], style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (rating > 0) RatingWidget(rating: rating, size: 12, showValue: true),
            ],
          ),
          SizedBox(height: 4),
          Text(item['umkmName'], style: AppTextStyles.caption),
          SizedBox(height: 8),
          Text(item['description'] ?? '', style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          SizedBox(height: 10),
          if ((item['skills'] as List<String>).isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: (item['skills'] as List<String>).map((s) => Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(6)),
                child: Text(s, style: AppTextStyles.caption.copyWith(color: AppColors.primaryDark, fontSize: 10)),
              )).toList(),
            ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.category_outlined, size: 13, color: AppColors.textTertiary),
              SizedBox(width: 4),
              Text(item['category'], style: AppTextStyles.caption),
              Spacer(),
              Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textTertiary),
              SizedBox(width: 4),
              Text('${date.day}/${date.month}/${date.year}', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioGridCard(Map<String, dynamic> item) {
    final rating = item['rating'] as double;
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Icon(Icons.work_outline_rounded, color: Colors.white.withValues(alpha: 0.7), size: 24)),
          ),
          SizedBox(height: 10),
          Text(item['title'], style: AppTextStyles.labelMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
          SizedBox(height: 4),
          Text(item['umkmName'], style: AppTextStyles.caption),
          Spacer(),
          if (rating > 0) RatingWidget(rating: rating, size: 10, showValue: true),
        ],
      ),
    );
  }
}

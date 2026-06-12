import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Reusable dialog for writing a review with star rating selector
class WriteReviewDialog extends StatefulWidget {
  final String? targetName;
  final String? projectTitle;
  final Function(double rating, String comment) onSubmit;

  const WriteReviewDialog({
    super.key,
    this.targetName,
    this.projectTitle,
    required this.onSubmit,
  });

  @override
  State<WriteReviewDialog> createState() => _WriteReviewDialogState();
}

class _WriteReviewDialogState extends State<WriteReviewDialog> {
  double _selectedRating = 0;
  final _commentController = TextEditingController();
  
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
          SizedBox(height: 20),
          Text('Tulis Ulasan', style: AppTextStyles.h3),
          if (widget.targetName != null) ...[
            SizedBox(height: 4),
            Text('Untuk: ${widget.targetName}', style: AppTextStyles.bodySmall),
          ],
          if (widget.projectTitle != null) ...[
            SizedBox(height: 2),
            Text('Proyek: ${widget.projectTitle}', style: AppTextStyles.caption),
          ],
          SizedBox(height: 20),
          
          // Star Rating Selector
          Center(
            child: Column(
              children: [
                Text('Berikan Penilaian', style: AppTextStyles.labelMedium),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1.0;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRating = starValue),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: AnimatedScale(
                          scale: _selectedRating >= starValue ? 1.2 : 1.0,
                          duration: Duration(milliseconds: 200),
                          child: Icon(
                            _selectedRating >= starValue ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: _selectedRating >= starValue ? AppColors.starFilled : AppColors.starEmpty,
                            size: 40,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 6),
                Text(
                  _selectedRating == 0 ? 'Tap bintang untuk memberi rating'
                      : _selectedRating <= 2 ? 'Kurang Baik'
                      : _selectedRating <= 3 ? 'Cukup'
                      : _selectedRating <= 4 ? 'Baik'
                      : 'Sangat Baik! ⭐',
                  style: AppTextStyles.caption.copyWith(
                    color: _selectedRating > 0 ? AppColors.starFilled : AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          
          // Comment
          TextFormField(
            controller: _commentController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Tulis komentar Anda (min. 10 karakter)...',
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          SizedBox(height: 20),
          
          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_selectedRating == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Mohon beri rating terlebih dahulu'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
                  );
                  return;
                }
                if (_commentController.text.trim().length < 10) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Komentar minimal 10 karakter'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
                  );
                  return;
                }
                widget.onSubmit(_selectedRating, _commentController.text.trim());
                Navigator.pop(context);
              },
              icon: Icon(Icons.send_rounded),
              label: Text('Kirim Ulasan', style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Helper to show the review dialog
void showWriteReviewDialog(
  BuildContext context, {
  String? targetName,
  String? projectTitle,
  required Function(double rating, String comment) onSubmit,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: WriteReviewDialog(
        targetName: targetName,
        projectTitle: projectTitle,
        onSubmit: onSubmit,
      ),
    ),
  );
}

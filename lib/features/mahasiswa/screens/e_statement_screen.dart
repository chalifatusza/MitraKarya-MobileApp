import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';

class EStatementScreen extends StatefulWidget {
  const EStatementScreen({super.key});

  @override
  State<EStatementScreen> createState() => _EStatementScreenState();
}

class _EStatementScreenState extends State<EStatementScreen> {
  String _selectedPeriod = 'Semua';
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final name = auth.userProfile?['name'] ?? 'Mahasiswa';
    final email = auth.userProfile?['email'] ?? '';
    final university = auth.userProfile?['university'] ?? '';

    final dp = Provider.of<DataProvider>(context);
    final userId = auth.userId ?? '';

    // Only show projects this mahasiswa applied to or was assigned to
    final appliedProjectIds = dp.getApplicationsByMahasiswa(userId).map((a) => a.projectId).toSet();
    final myProjects = dp.projects.where(
      (p) => appliedProjectIds.contains(p.id) || p.mahasiswaId == userId,
    ).toList();
    
    // Apply period filter
    final filteredProjects = _filterByPeriod(myProjects);
    final filteredCompleted = filteredProjects.where((p) => p.status == 'completed').toList();
    final filteredInProgress = filteredProjects.where((p) => p.status == 'in_progress').toList();
    final totalEarnings = filteredCompleted.fold<double>(0, (sum, p) => sum + p.budgetMin);
    final avgRating = dp.averageRating;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('E-Statement', style: AppTextStyles.h3),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.primaryDark.withOpacity(0.2), blurRadius: 16, offset: Offset(0, 6))],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(name.isNotEmpty ? name[0] : 'M', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                        if (university.isNotEmpty) Text(university, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                        SizedBox(height: 2),
                        Text(email, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text('MitraKarya', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Summary Stats
            Row(
              children: [
                Expanded(child: _buildMiniStat('Selesai', '${filteredCompleted.length}', AppColors.success)),
                SizedBox(width: 10),
                Expanded(child: _buildMiniStat('Berjalan', '${filteredInProgress.length}', AppColors.warning)),
                SizedBox(width: 10),
                Expanded(child: _buildMiniStat('Total', 'Rp ${_formatCurrency(totalEarnings)}', AppColors.primaryAccent)),
                SizedBox(width: 10),
                Expanded(child: _buildMiniStat('Rating', avgRating > 0 ? avgRating.toStringAsFixed(1) : '-', AppColors.starFilled)),
              ],
            ),
            SizedBox(height: 24),

            // Period filter
            Text('Periode', style: AppTextStyles.h4),
            SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  CategoryChip(label: 'Semua', isSelected: _selectedPeriod == 'Semua', onTap: () => setState(() => _selectedPeriod = 'Semua')),
                  SizedBox(width: 8),
                  CategoryChip(label: '3 Bulan', isSelected: _selectedPeriod == '3 Bulan', onTap: () => setState(() => _selectedPeriod = '3 Bulan')),
                  SizedBox(width: 8),
                  CategoryChip(label: '6 Bulan', isSelected: _selectedPeriod == '6 Bulan', onTap: () => setState(() => _selectedPeriod = '6 Bulan')),
                  SizedBox(width: 8),
                  CategoryChip(label: '1 Tahun', isSelected: _selectedPeriod == '1 Tahun', onTap: () => setState(() => _selectedPeriod = '1 Tahun')),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Project History
            Text('Riwayat Proyek', style: AppTextStyles.h4),
            SizedBox(height: 12),
            if (filteredProjects.isEmpty)
              EmptyStateWidget(icon: Icons.description_outlined, title: 'Belum Ada Data', subtitle: _selectedPeriod == 'Semua' ? 'Riwayat proyek akan muncul di sini' : 'Tidak ada proyek dalam periode $_selectedPeriod')
            else
              ...filteredProjects.map((p) => Container(
                    margin: EdgeInsets.only(bottom: 10),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: p.status == 'completed'
                                ? AppColors.successLight
                                : p.status == 'in_progress'
                                    ? AppColors.warningLight
                                    : AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            p.status == 'completed' ? Icons.check_circle_outline : Icons.work_outline,
                            color: p.status == 'completed' ? AppColors.success : p.status == 'in_progress' ? AppColors.warning : AppColors.primaryAccent,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title, style: AppTextStyles.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                              SizedBox(height: 2),
                              Text(p.umkmName, style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(p.budgetRange, style: AppTextStyles.labelMedium.copyWith(color: AppColors.success, fontSize: 11)),
                            SizedBox(height: 2),
                            StatusBadge(status: p.status),
                          ],
                        ),
                      ],
                    ),
                  )),
            SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : () => _downloadPDF(context, auth),
                      icon: _isGenerating
                          ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Icon(Icons.download_rounded),
                      label: Text(_isGenerating ? 'Generating...' : 'Download', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _isGenerating ? null : () => _sharePDF(context, auth),
                      icon: Icon(Icons.share_rounded),
                      label: Text('Bagikan', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.primaryAccent, side: BorderSide(color: AppColors.primaryAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                // Email button
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isGenerating ? null : () => _sendViaEmail(context, auth),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.primaryDark, side: BorderSide(color: AppColors.primaryDark), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: Icon(Icons.email_outlined),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.labelMedium.copyWith(color: color, fontSize: 12), textAlign: TextAlign.center),
          SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 9)),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}jt';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}rb';
    return '$amount';
  }

  List<dynamic> _filterByPeriod(List<dynamic> projects) {
    if (_selectedPeriod == 'Semua') return projects;
    final now = DateTime.now();
    late DateTime cutoff;
    switch (_selectedPeriod) {
      case '3 Bulan':
        cutoff = now.subtract(Duration(days: 90));
        break;
      case '6 Bulan':
        cutoff = now.subtract(Duration(days: 180));
        break;
      case '1 Tahun':
        cutoff = now.subtract(Duration(days: 365));
        break;
      default:
        return projects;
    }
    return projects.where((p) => p.createdAt.isAfter(cutoff)).toList();
  }

  // ==================== PDF GENERATION ====================

  pw.Document _buildPdfDocument(AuthProvider auth) {
    final name = auth.userProfile?['name'] ?? 'Mahasiswa';
    final email = auth.userProfile?['email'] ?? '';
    final university = auth.userProfile?['university'] ?? '';
    final major = auth.userProfile?['major'] ?? '';
    final dp = Provider.of<DataProvider>(context, listen: false);
    final authId = auth.userId ?? '';
    // Only include projects this mahasiswa applied to or was assigned to
    final appliedIds = dp.getApplicationsByMahasiswa(authId).map((a) => a.projectId).toSet();
    final allProjects = dp.projects.where(
      (p) => appliedIds.contains(p.id) || p.mahasiswaId == authId,
    ).toList();
    final completedProjects = allProjects.where((p) => p.status == 'completed').toList();
    final totalEarnings = completedProjects.fold<double>(0, (sum, p) => sum + p.budgetMin);
    final avgRating = dp.averageRating;

    final pdf = pw.Document();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(40),
      header: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('MitraKarya', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.Text('E-Statement', style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600)),
            ],
          ),
          pw.Divider(color: PdfColors.blue200),
          pw.SizedBox(height: 10),
        ],
      ),
      footer: (pw.Context context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Generated by MitraKarya App', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey400)),
          pw.Text('Halaman ${context.pageNumber}/${context.pagesCount}', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey400)),
        ],
      ),
      build: (pw.Context context) => [
        // Profile Info
        pw.Container(
          padding: pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue50,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Informasi Mahasiswa', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 8),
              pw.Text('Nama: $name', style: pw.TextStyle(fontSize: 11)),
              pw.Text('Email: $email', style: pw.TextStyle(fontSize: 11)),
              if (university.isNotEmpty) pw.Text('Universitas: $university', style: pw.TextStyle(fontSize: 11)),
              if (major.isNotEmpty) pw.Text('Program Studi: $major', style: pw.TextStyle(fontSize: 11)),
              pw.Text('Tanggal: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: pw.TextStyle(fontSize: 11)),
            ],
          ),
        ),
        pw.SizedBox(height: 20),

        // Summary
        pw.Text('Ringkasan', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          children: [
            _pdfStatCard('Total Proyek', '${allProjects.length}'),
            _pdfStatCard('Selesai', '${completedProjects.length}'),
            _pdfStatCard('Total Pendapatan', 'Rp ${_formatCurrency(totalEarnings)}'),
            _pdfStatCard('Rating', avgRating > 0 ? avgRating.toStringAsFixed(1) : '-'),
          ],
        ),
        pw.SizedBox(height: 20),

        // Projects Table
        pw.Text('Riwayat Proyek', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        if (allProjects.isNotEmpty)
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: pw.FlexColumnWidth(1),
              1: pw.FlexColumnWidth(3),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(1.5),
              4: pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.blue100),
                children: [
                  _pdfTableHeader('No'),
                  _pdfTableHeader('Proyek'),
                  _pdfTableHeader('UMKM'),
                  _pdfTableHeader('Budget'),
                  _pdfTableHeader('Status'),
                ],
              ),
              ...allProjects.asMap().entries.map((e) {
                final i = e.key;
                final p = e.value;
                return pw.TableRow(
                  children: [
                    _pdfTableCell('${i + 1}'),
                    _pdfTableCell(p.title),
                    _pdfTableCell(p.umkmName),
                    _pdfTableCell(p.budgetRange),
                    _pdfTableCell(p.status == 'completed' ? 'Selesai' : p.status == 'in_progress' ? 'Berjalan' : 'Terbuka'),
                  ],
                );
              }),
            ],
          ),
        pw.SizedBox(height: 20),

        // Reviews
        if (dp.reviews.isNotEmpty) ...[
          pw.Text('Ulasan Diterima', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          ...dp.reviews.map((r) => pw.Container(
                margin: pw.EdgeInsets.only(bottom: 8),
                padding: pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300, width: 0.5), borderRadius: pw.BorderRadius.circular(4)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(r.reviewerName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.Text('${'★' * r.rating.round()}${'☆' * (5 - r.rating.round())}', style: pw.TextStyle(fontSize: 10, color: PdfColors.amber)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(r.comment, style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  ],
                ),
              )),
        ],
      ],
    ));

    return pdf;
  }

  pw.Widget _pdfStatCard(String label, String value) {
    return pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.blue200), borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Column(children: [
        pw.Text(value, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.SizedBox(height: 2),
        pw.Text(label, style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
      ]),
    );
  }

  pw.Widget _pdfTableHeader(String text) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(6),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
    );
  }

  pw.Widget _pdfTableCell(String text) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(6),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 9)),
    );
  }

  Future<void> _downloadPDF(BuildContext context, AuthProvider auth) async {
    setState(() => _isGenerating = true);
    try {
      final pdf = _buildPdfDocument(auth);
      final bytes = await pdf.save();
      final fileName = 'MitraKarya_EStatement_${DateTime.now().day}${DateTime.now().month}${DateTime.now().year}.pdf';

      // Try to save to public Downloads folder on Android
      String savedPath = '';
      try {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          final file = File('${downloadDir.path}/$fileName');
          await file.writeAsBytes(bytes);
          savedPath = file.path;
        }
      } catch (_) {}

      // Fallback: save to app documents dir
      if (savedPath.isEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);
        savedPath = file.path;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PDF berhasil disimpan!', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(savedPath.contains('Download') ? 'Tersimpan di folder Download' : fileName, style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 5),
            action: SnackBarAction(
              label: 'BUKA',
              textColor: Colors.white,
              onPressed: () {
                OpenFile.open(savedPath);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal generate PDF: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _sharePDF(BuildContext context, AuthProvider auth) async {
    setState(() => _isGenerating = true);
    try {
      final pdf = _buildPdfDocument(auth);
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'MitraKarya_EStatement.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal share PDF: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _sendViaEmail(BuildContext context, AuthProvider auth) async {
    setState(() => _isGenerating = true);
    try {
      final pdf = _buildPdfDocument(auth);
      final fileName = 'MitraKarya_EStatement_${DateTime.now().day}${DateTime.now().month}${DateTime.now().year}.pdf';
      // Share PDF — the system share sheet lets user choose email app
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: fileName,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal kirim via email: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }
}

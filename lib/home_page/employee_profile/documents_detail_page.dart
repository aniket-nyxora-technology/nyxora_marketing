import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DocumentsDetailPage extends StatelessWidget {
  const DocumentsDetailPage({super.key});

  Future<void> _downloadDocument(BuildContext context, String filename) async {
    try {
      Directory? directory;
      if (Platform.isAndroid) {
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) status = await Permission.manageExternalStorage.request();
        directory = !status.isGranted ? await getApplicationDocumentsDirectory() : Directory('/storage/emulated/0/Download');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      String filePath = '${directory!.path}/$filename';
      File file = File(filePath);
      await file.writeAsBytes([0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x35]);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Successfully downloaded "$filename"!'), backgroundColor: const Color(0xFF10B981)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: ${e.toString()}'), backgroundColor: Colors.red));
      }
    }
  }

  void _openDocumentPreview(BuildContext context, String filename, String subtitle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(filename, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const Divider(height: 24),
              const Text('Official Verified Record', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F3966))),
              const SizedBox(height: 8),
              const Text('This document has been verified by the HR Department.', style: TextStyle(fontSize: 11, color: Color(0xFF334155))),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F3966), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  icon: const Icon(Icons.download_rounded, color: Colors.white),
                  label: const Text('Download to Device', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.pop(context);
                    _downloadDocument(context, filename);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Employee Documents', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _documentRow(context, 'Employment_Contract.pdf', 'Signed on Jan 15, 2024 • 1.8 MB'),
          const SizedBox(height: 8),
          _documentRow(context, 'Salary_Slips_Aug_2026.pdf', 'Generated on Aug 31, 2026 • 450 KB'),
          const SizedBox(height: 8),
          _documentRow(context, 'Tax_Declaration_FY26-27.pdf', 'Verified • 820 KB'),
        ],
      ),
    );
  }

  Widget _documentRow(BuildContext context, String filename, String subtitle) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openDocumentPreview(context, filename, subtitle),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFF2563EB), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(filename, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.download_rounded, color: Color(0xFF0F3966), size: 20),
                  onPressed: () => _downloadDocument(context, filename),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class StartOfDayPage extends StatefulWidget {
  const StartOfDayPage({super.key});

  @override
  State<StartOfDayPage> createState() => _StartOfDayPageState();
}

class _StartOfDayPageState extends State<StartOfDayPage> {
  final TextEditingController _sodController = TextEditingController(text: '1. ');
  bool isSodSubmitted = false;

  void _handleTextChange(String value) {
    if (value.isEmpty) {
      _sodController.text = '1. ';
      _sodController.selection = TextSelection.fromPosition(TextPosition(offset: _sodController.text.length));
      return;
    }

    List<String> lines = value.split('\n');
    List<String> formattedLines = [];
    int counter = 1;

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      String cleanLine = line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();

      if (i == lines.length - 1 && line.isEmpty && lines.length > 1) {
        formattedLines.add('$counter. ');
      } else if (cleanLine.isNotEmpty || lines.length == 1) {
        formattedLines.add('$counter. $cleanLine');
        counter++;
      } else {
        formattedLines.add('');
      }
    }

    String newText = formattedLines.join('\n');
    if (newText != value) {
      _sodController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.fromPosition(TextPosition(offset: newText.length)),
      );
    }
  }

  void _submitSod() {
    List<String> lines = _sodController.text.split('\n');
    List<String> validLines = lines.where((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim().isNotEmpty).toList();

    if (validLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one valid task before submitting!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _sodController.text = validLines.join('\n');
      isSodSubmitted = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Start of Day (SOD) plan submitted successfully to Manager!'), backgroundColor: Color(0xFF10B981)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Start of Day (SOD)', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.wb_sunny_rounded, color: Color(0xFFEAB308), size: 20),
                  SizedBox(width: 8),
                  Text('Start of Day Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Type your tasks. Press Enter to auto-generate serial numbers.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              TextField(
                controller: _sodController,
                maxLines: 6,
                enabled: !isSodSubmitted,
                onChanged: _handleTextChange,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSodSubmitted ? Colors.grey : const Color(0xFF0F3966),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSodSubmitted ? null : _submitSod,
                  child: Text(isSodSubmitted ? 'SOD Submitted' : 'Submit SOD to Manager', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
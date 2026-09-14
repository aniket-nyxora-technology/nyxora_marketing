import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  List<Map<String, dynamic>> _projectsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  void _fetchProjects() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getProjects();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'] ?? response['projects'];
      if (rawData is List) {
        setState(() {
          _projectsList = rawData.map<Map<String, dynamic>>((item) {
            return {
              'title': item['name'] ?? item['title'] ?? 'Company Project',
              'role': item['role'] ?? item['description'] ?? 'Marketing Team',
              'progress': item['progress'] ?? 'Progress: Active',
              'icon': Icons.trending_up_rounded,
              'color': const Color(0xFF10B981),
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() {
        // Fallback default list if API returns empty or fails in test environment
        _projectsList = [
          {
            'title': 'Q4 Lead Generation & ROAS Optimization',
            'role': 'Marketing Lead',
            'progress': 'Progress: 75%',
            'icon': Icons.trending_up_rounded,
            'color': const Color(0xFF10B981)
          },
          {
            'title': 'Nyxora Mobile App UI Redesign',
            'role': 'Product Strategy',
            'progress': 'Progress: 40%',
            'icon': Icons.phone_iphone_rounded,
            'color': const Color(0xFF3B82F6)
          },
          {
            'title': 'Annual Brand Awareness Campaign',
            'role': 'Brand Manager',
            'progress': 'Progress: 90%',
            'icon': Icons.campaign_rounded,
            'color': const Color(0xFF8B5CF6)
          },
        ];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Assigned Projects', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F3966)))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _projectsList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Active Company Projects', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                SizedBox(height: 12),
              ],
            );
          }
          final project = _projectsList[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _projectCard(
              project['title'],
              project['role'],
              project['progress'],
              project['icon'],
              project['color'],
            ),
          );
        },
      ),
    );
  }

  Widget _projectCard(String title, String role, String progress, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text('Role: $role', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(progress, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
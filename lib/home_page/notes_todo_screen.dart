import 'package:flutter/material.dart';
import 'scroll_to_top_button.dart';

class NoteTodoItem {
  String id;
  String title;
  String description;
  bool isTodo;
  bool isCompleted;
  String priority; // 'High', 'Medium', 'Low'
  DateTime createdAt;
  DateTime? dueDate;

  NoteTodoItem({
    required this.id,
    required this.title,
    required this.description,
    this.isTodo = true,
    this.isCompleted = false,
    this.priority = 'Medium',
    required this.createdAt,
    this.dueDate,
  });
}

class NotesTodoScreen extends StatefulWidget {
  const NotesTodoScreen({super.key});

  @override
  State<NotesTodoScreen> createState() => _NotesTodoScreenState();
}

class _NotesTodoScreenState extends State<NotesTodoScreen> {
  String _selectedFilter = 'All'; // 'All', 'To-Do', 'Completed', 'Notes'
  String _searchQuery = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  final List<NoteTodoItem> _items = [
    NoteTodoItem(
      id: '1',
      title: 'Follow-up with Apex Logistics on 10% discount',
      description: 'Discuss commercial terms with Mr. Rajesh Sharma before Friday contract sign-off.',
      isTodo: true,
      isCompleted: false,
      priority: 'High',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    NoteTodoItem(
      id: '2',
      title: 'Send revised quotation to Anand Steel & Alloys',
      description: 'Update pricing for 50 tonnes of TMT bars with freight charges included.',
      isTodo: true,
      isCompleted: true,
      priority: 'Medium',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      dueDate: DateTime.now(),
    ),
    NoteTodoItem(
      id: '3',
      title: 'Client Meeting Note: Kalyani Industries',
      description: 'Customer requested samples of galvanized coils. Delivery lead time: 10 days max. Key contact: Suresh (Procurement Head).',
      isTodo: false,
      isCompleted: false,
      priority: 'Medium',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    NoteTodoItem(
      id: '4',
      title: 'Prepare Okhla Industrial Area field visit route',
      description: 'Cluster 4 client visits in Okhla Phase 3 to save transit time between 11 AM and 4 PM.',
      isTodo: true,
      isCompleted: false,
      priority: 'High',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    NoteTodoItem(
      id: '5',
      title: 'Quarterly Sales Target Calculation',
      description: 'Target: ₹45 Lakhs. Achieved till date: ₹32.8 Lakhs. Need ₹12.2 Lakhs in next 18 days.',
      isTodo: false,
      isCompleted: false,
      priority: 'Low',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  List<NoteTodoItem> get _filteredItems {
    return _items.where((item) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!item.title.toLowerCase().contains(q) && !item.description.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_selectedFilter == 'To-Do') {
        return item.isTodo && !item.isCompleted;
      } else if (_selectedFilter == 'Completed') {
        return item.isTodo && item.isCompleted;
      } else if (_selectedFilter == 'Notes') {
        return !item.isTodo;
      }
      return true;
    }).toList();
  }

  void _showAddModal({NoteTodoItem? existingItem}) {
    final titleController = TextEditingController(text: existingItem?.title ?? '');
    final descController = TextEditingController(text: existingItem?.description ?? '');
    bool isTodo = existingItem?.isTodo ?? true;
    String priority = existingItem?.priority ?? 'Medium';
    DateTime? dueDate = existingItem?.dueDate ?? (isTodo ? DateTime.now().add(const Duration(days: 1)) : null);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF333B47),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          existingItem == null ? 'Add New Item' : 'Edit Item',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Toggle Todo vs Note
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => setModalState(() => isTodo = true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isTodo ? const Color(0xFF2563EB) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'To-Do',
                                    style: TextStyle(
                                      color: isTodo ? Colors.white : const Color(0xFF64748B),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setModalState(() => isTodo = false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: !isTodo ? const Color(0xFF2563EB) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Note',
                                    style: TextStyle(
                                      color: !isTodo ? Colors.white : const Color(0xFF64748B),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15),
                      decoration: InputDecoration(
                        hintText: isTodo ? 'Task Title (e.g. Call Client for PO)' : 'Note Title (e.g. Meeting Minutes)',
                        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 4,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Add details, client requests, or checklist items...',
                        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Priority selector
                    const Text('Priority Level', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['High', 'Medium', 'Low'].map((p) {
                        final isSelected = priority == p;
                        Color pColor = p == 'High'
                            ? const Color(0xFFEF4444)
                            : (p == 'Medium' ? const Color(0xFFF59E0B) : const Color(0xFF2DD4BF));
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(p),
                            selected: isSelected,
                            onSelected: (_) => setModalState(() => priority = p),
                            selectedColor: pColor.withValues(alpha: 0.2),
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected ? pColor : const Color(0xFF64748B),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: isSelected ? pColor : const Color(0xFFE2E8F0),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (titleController.text.trim().isEmpty) return;
                          setState(() {
                            if (existingItem != null) {
                              existingItem.title = titleController.text.trim();
                              existingItem.description = descController.text.trim();
                              existingItem.isTodo = isTodo;
                              existingItem.priority = priority;
                              existingItem.dueDate = dueDate;
                            } else {
                              _items.insert(
                                0,
                                NoteTodoItem(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  title: titleController.text.trim(),
                                  description: descController.text.trim(),
                                  isTodo: isTodo,
                                  priority: priority,
                                  createdAt: DateTime.now(),
                                  dueDate: dueDate,
                                ),
                              );
                            }
                          });
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          existingItem == null ? 'Save Entry' : 'Update Entry',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _items.where((i) => i.isTodo && !i.isCompleted).length;
    final completedCount = _items.where((i) => i.isTodo && i.isCompleted).length;
    final notesCount = _items.where((i) => !i.isTodo).length;

    void safeNavigateBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        safeNavigateBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F3966),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
            onPressed: safeNavigateBack,
          ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Employee Notes & To-Do',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Daily action items & customer notes',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
          // Metrics Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF0F3966),
            child: Row(
              children: [
                _buildStatBadge('Pending', '$pendingCount', const Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                _buildStatBadge('Done', '$completedCount', const Color(0xFF10B981)),
                const SizedBox(width: 8),
                _buildStatBadge('Notes', '$notesCount', const Color(0xFF2DD4BF)),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search notes or tasks...',
                hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: ['All', 'To-Do', 'Completed', 'Notes'].map((f) {
                final isSelected = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedFilter = f),
                    backgroundColor: Colors.white,
                    selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.25),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF2DD4BF) : const Color(0xFF64748B),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: isSelected ? const Color(0xFF2DD4BF) : const Color(0xFFE2E8F0),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // Items List
          Expanded(
            child: _filteredItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_outlined, size: 48, color: const Color(0xFF64748B).withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        const Text(
                          'No entries found',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap the "+" button below to add your first note or task.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      return _buildItemCard(item);
                    },
                  ),
          ),
        ],
      ),
      ScrollToTopFab(
        scrollController: _scrollController,
        bottomOffset: 80,
        rightOffset: 16,
      ),
    ],
  ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Entry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showAddModal(),
      ),
    ),
  );
}

  Widget _buildStatBadge(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500)),
            Text(count, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(NoteTodoItem item) {
    Color priorityColor = item.priority == 'High'
        ? const Color(0xFFEF4444)
        : (item.priority == 'Medium' ? const Color(0xFFF59E0B) : const Color(0xFF2DD4BF));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isCompleted ? const Color(0xFF10B981).withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.isTodo)
                  Padding(
                    padding: const EdgeInsets.only(right: 10, top: 1),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          item.isCompleted = !item.isCompleted;
                        });
                      },
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: item.isCompleted ? const Color(0xFF10B981) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: item.isCompleted ? const Color(0xFF10B981) : const Color(0xFF64748B),
                            width: 1.8,
                          ),
                        ),
                        child: item.isCompleted
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                            : null,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 10, top: 2),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.sticky_note_2_outlined, color: Color(0xFF2DD4BF), size: 16),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: item.isCompleted ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          style: TextStyle(
                            color: item.isCompleted ? const Color(0xFF475569) : const Color(0xFF64748B),
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 18),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  onSelected: (val) {
                    if (val == 'edit') {
                      _showAddModal(existingItem: item);
                    } else if (val == 'delete') {
                      setState(() {
                        _items.removeWhere((i) => i.id == item.id);
                      });
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 16, color: Color(0xFF2DD4BF)),
                          SizedBox(width: 8),
                          Text('Edit', style: TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${item.priority} Priority',
                    style: TextStyle(color: priorityColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                if (item.dueDate != null) ...[
                  Icon(Icons.calendar_today_outlined, size: 12, color: const Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    'Due ${item.dueDate!.day}/${item.dueDate!.month}',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  ),
                ],
                const Spacer(),
                Text(
                  item.isTodo ? 'To-Do' : 'Note',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

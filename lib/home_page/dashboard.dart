// import 'package:flutter/material.dart';
// import 'package:bazaar_flow/services/api_service.dart';
//
// // Filter Dimensions Model
// class DashboardFilterData {
//   String dateFrom;
//   String dateTo;
//   String branch;
//   String campaign;
//   String platform;
//   String channel;
//   String leadSource;
//   String product;
//   String country;
//   String state;
//   String city;
//   String salesTeam;
//   String salesperson;
//
//   DashboardFilterData({
//     this.dateFrom = '',
//     this.dateTo = '',
//     this.branch = 'All branches',
//     this.campaign = 'All campaigns',
//     this.platform = 'All platforms',
//     this.channel = 'All channels',
//     this.leadSource = 'All sources',
//     this.product = 'All products',
//     this.country = 'All countries',
//     this.state = 'All states',
//     this.city = 'All cities',
//     this.salesTeam = 'All teams',
//     this.salesperson = 'All salespeople',
//   });
//
//   int get activeCount {
//     int count = 0;
//     if (dateFrom.isNotEmpty) count++;
//     if (dateTo.isNotEmpty) count++;
//     if (branch != 'All branches') count++;
//     if (campaign != 'All campaigns') count++;
//     if (platform != 'All platforms') count++;
//     if (channel != 'All channels') count++;
//     if (leadSource != 'All sources') count++;
//     if (product != 'All products') count++;
//     if (country != 'All countries') count++;
//     if (state != 'All states') count++;
//     if (city != 'All cities') count++;
//     if (salesTeam != 'All teams') count++;
//     if (salesperson != 'All salespeople') count++;
//     return count;
//   }
//
//   void reset() {
//     dateFrom = '';
//     dateTo = '';
//     branch = 'All branches';
//     campaign = 'All campaigns';
//     platform = 'All platforms';
//     channel = 'All channels';
//     leadSource = 'All sources';
//     product = 'All products';
//     country = 'All countries';
//     state = 'All states';
//     city = 'All cities';
//     salesTeam = 'All teams';
//     salesperson = 'All salespeople';
//   }
// }
//
// class DashboardView extends StatefulWidget {
//   const DashboardView({super.key});
//
//   @override
//   State<DashboardView> createState() => _DashboardViewState();
// }
//
// class _DashboardViewState extends State<DashboardView> {
//   DashboardFilterData _filters = DashboardFilterData();
//   late Future<Map<String, dynamic>?> _dashboardFuture;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadDashboardData();
//   }
//
//   void _loadDashboardData() {
//     _dashboardFuture = ApiService.getDashboardData();
//   }
//
//   void _openFilterModal() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => _FilterPerformanceModal(
//         initialFilters: _filters,
//         onApply: (applied) {
//           setState(() {
//             _filters = applied;
//             // You can also pass filter parameters to ApiService.getDashboardData() if backend supports it
//           });
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     const tealColor = Color(0xFF005F60);
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: FutureBuilder<Map<String, dynamic>?>(
//         future: _dashboardFuture,
//         builder: (context, snapshot) {
//           // Default fallback values if loading or error
//           Map<String, dynamic> metrics = {
//             'totalSpend': 0,
//             'leads': 0,
//             'qualifiedLeads': 0,
//             'opportunities': 0,
//             'sales': 0,
//             'revenue': 0,
//             'pendingLeads': 0,
//             'campaignsRunning': 0,
//             'pipelineValue': 0,
//             'costPerLead': 0,
//             'costPerQualifiedLead': 0,
//             'customerAcquisitionCost': 0,
//             'conversionRate': 0,
//             'roas': 0,
//             'roi': 0,
//           };
//
//           if (snapshot.hasData && snapshot.data != null && snapshot.data!['success'] == true) {
//             metrics = snapshot.data!['data'] ?? metrics;
//           }
//
//           return RefreshIndicator(
//             onRefresh: () async {
//               setState(() {
//                 _loadDashboardData();
//               });
//             },
//             child: SingleChildScrollView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Top Section
//                   Wrap(
//                     alignment: WrapAlignment.spaceBetween,
//                     crossAxisAlignment: WrapCrossAlignment.center,
//                     spacing: 12,
//                     runSpacing: 10,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: const [
//                               Icon(Icons.campaign_outlined, size: 16, color: Color(0xFF0D9488)),
//                               SizedBox(width: 6),
//                               Text(
//                                 'GROWTH INTELLIGENCE',
//                                 style: TextStyle(
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.bold,
//                                   letterSpacing: 1.1,
//                                   color: Color(0xFF0D9488),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 6),
//                           const Text(
//                             'Marketing Dashboard',
//                             style: TextStyle(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF0F172A),
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           const Text(
//                             'Measure the full journey from campaign spend to revenue and return.',
//                             style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
//                           ),
//                         ],
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: const Color(0xFFE2E8F0)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: const [
//                             Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF0D9488)),
//                             SizedBox(width: 6),
//                             Text(
//                               'Reporting period: ',
//                               style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
//                             ),
//                             Text(
//                               'This month',
//                               style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 18),
//
//                   // Dashboard Filters Bar
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: const Color(0xFFE2E8F0)),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFE6FFFA),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: const Icon(Icons.filter_alt_outlined, size: 18, color: Color(0xFF0D9488)),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Wrap(
//                                 crossAxisAlignment: WrapCrossAlignment.center,
//                                 spacing: 6,
//                                 runSpacing: 2,
//                                 children: [
//                                   const Text(
//                                     'Dashboard filters',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.bold,
//                                       color: Color(0xFF0F172A),
//                                     ),
//                                   ),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                                     decoration: BoxDecoration(
//                                       color: const Color(0xFFF1F5F9),
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                     child: Text(
//                                       '${_filters.activeCount} active',
//                                       style: const TextStyle(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.bold,
//                                         color: Color(0xFF64748B),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 2),
//                               const Text(
//                                 'Refine the data shown across your marketing dashboard',
//                                 style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton.icon(
//                           onPressed: _openFilterModal,
//                           icon: const Icon(Icons.filter_alt_outlined, size: 15),
//                           label: const Text('Open filters', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: tealColor,
//                             foregroundColor: Colors.white,
//                             elevation: 0,
//                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 22),
//
//                   // Marketing Performance Header
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: const [
//                       Text(
//                         'Marketing performance',
//                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
//                       ),
//                       Text(
//                         'Live • Synced',
//                         style: TextStyle(fontSize: 11.5, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//
//                   // 6 Performance Metric Cards (Mapped with Live Data)
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: [
//                         _buildMetricCard('Total Spend', '₹${metrics['totalSpend']}', Icons.attach_money_rounded, const Color(0xFFF97316), const Color(0xFFFFF7ED)),
//                         const SizedBox(width: 12),
//                         _buildMetricCard('Leads Generated', '${metrics['leads']}', Icons.people_outline_rounded, const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
//                         const SizedBox(width: 12),
//                         _buildMetricCard('Qualified Leads', '${metrics['qualifiedLeads']}', Icons.adjust_rounded, const Color(0xFF0D9488), const Color(0xFFF0FDFA)),
//                         const SizedBox(width: 12),
//                         _buildMetricCard('Opportunities', '${metrics['opportunities']}', Icons.bar_chart_rounded, const Color(0xFF8B5CF6), const Color(0xFFF5F3FF)),
//                         const SizedBox(width: 12),
//                         _buildMetricCard('Sales', '${metrics['sales']}', Icons.trending_up_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5)),
//                         const SizedBox(width: 12),
//                         _buildMetricCard('Revenue', '₹${metrics['revenue']}', Icons.attach_money_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5)),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Efficiency & Return + Lifecycle Pulse
//                   LayoutBuilder(
//                     builder: (context, constraints) {
//                       final isWide = constraints.maxWidth > 850;
//                       return Flex(
//                         direction: isWide ? Axis.horizontal : Axis.vertical,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Efficiency & return
//                           Expanded(
//                             flex: isWide ? 6 : 0,
//                             child: Container(
//                               padding: const EdgeInsets.all(18),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(14),
//                                 border: Border.all(color: const Color(0xFFE2E8F0)),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: const [
//                                       Text(
//                                         'Efficiency & return',
//                                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
//                                       ),
//                                       Icon(Icons.north_east_rounded, size: 18, color: Color(0xFF0D9488)),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 3),
//                                   const Text(
//                                     'Unit economics for the selected view',
//                                     style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
//                                   ),
//                                   const SizedBox(height: 16),
//                                   Row(
//                                     children: [
//                                       _buildUnitCard('Cost Per Lead', '₹${metrics['costPerLead']}', 'Spend / generated leads'),
//                                       const SizedBox(width: 8),
//                                       _buildUnitCard('Cost Per Qualified Lead', '₹${metrics['costPerQualifiedLead']}', 'Spend / qualified leads'),
//                                       const SizedBox(width: 8),
//                                       _buildUnitCard('Acquisition Cost', '₹${metrics['customerAcquisitionCost']}', 'Spend / sales'),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Row(
//                                     children: [
//                                       _buildUnitCard('Conversion Rate', '${metrics['conversionRate']}%', 'Leads converted to sales'),
//                                       const SizedBox(width: 8),
//                                       _buildUnitCard('ROAS', '${metrics['roas']}x', 'Revenue / marketing spend'),
//                                       const SizedBox(width: 8),
//                                       _buildUnitCard('ROI', '${metrics['roi']}%', 'Return after marketing spend'),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           if (!isWide) const SizedBox(height: 16) else const SizedBox(width: 16),
//
//                           // Lifecycle pulse
//                           Expanded(
//                             flex: isWide ? 4 : 0,
//                             child: Container(
//                               padding: const EdgeInsets.all(18),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFF060D1A),
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: const [
//                                       Text(
//                                         'Lifecycle pulse',
//                                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
//                                       ),
//                                       Icon(Icons.north_east_rounded, size: 18, color: Colors.white54),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 3),
//                                   const Text(
//                                     'What needs attention now',
//                                     style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
//                                   ),
//                                   const SizedBox(height: 16),
//
//                                   _buildLifecycleTile(
//                                     icon: Icons.people_outline_rounded,
//                                     title: 'Pending Leads',
//                                     value: '${metrics['pendingLeads']}',
//                                     sub: 'Need follow-up',
//                                   ),
//                                   const SizedBox(height: 10),
//                                   _buildLifecycleTile(
//                                     icon: Icons.campaign_outlined,
//                                     title: 'Campaigns Running',
//                                     value: '${metrics['campaignsRunning']}',
//                                     sub: 'Across all platforms',
//                                   ),
//                                   const SizedBox(height: 10),
//                                   _buildLifecycleTile(
//                                     icon: Icons.trending_up_rounded,
//                                     title: 'Pipeline Value',
//                                     value: '₹${metrics['pipelineValue']}',
//                                     sub: 'Open opportunities',
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildMetricCard(String label, String value, IconData icon, Color iconColor, Color iconBg) {
//     return Container(
//       width: 155,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(7),
//             decoration: BoxDecoration(
//               color: iconBg,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 16, color: iconColor),
//           ),
//           const SizedBox(height: 16),
//           Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUnitCard(String title, String value, String subtitle) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF8FAFC),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(title, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
//             const SizedBox(height: 4),
//             Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
//             const SizedBox(height: 2),
//             Text(subtitle, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8)), maxLines: 1, overflow: TextOverflow.ellipsis),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLifecycleTile({
//     required IconData icon,
//     required String title,
//     required String value,
//     required String sub,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0F172A),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.white.withValues(alpha: 0.08),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 18, color: Colors.white70),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: const TextStyle(fontSize: 12, color: Colors.white)),
//                 const SizedBox(height: 2),
//                 Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
//               ],
//             ),
//           ),
//           Text(sub, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
//         ],
//       ),
//     );
//   }
// }
//
// // 13-Dimension Filter Modal with Fixed Constraint Overflow Handling
// class _FilterPerformanceModal extends StatefulWidget {
//   final DashboardFilterData initialFilters;
//   final ValueChanged<DashboardFilterData> onApply;
//
//   const _FilterPerformanceModal({
//     required this.initialFilters,
//     required this.onApply,
//   });
//
//   @override
//   State<_FilterPerformanceModal> createState() => _FilterPerformanceModalState();
// }
//
// class _FilterPerformanceModalState extends State<_FilterPerformanceModal> {
//   late TextEditingController _dateFromCtrl;
//   late TextEditingController _dateToCtrl;
//
//   late String _branch;
//   late String _campaign;
//   late String _platform;
//   late String _channel;
//   late String _leadSource;
//   late String _product;
//   late String _country;
//   late String _state;
//   late String _city;
//   late String _salesTeam;
//   late String _salesperson;
//
//   @override
//   void initState() {
//     super.initState();
//     _dateFromCtrl = TextEditingController(text: widget.initialFilters.dateFrom);
//     _dateToCtrl = TextEditingController(text: widget.initialFilters.dateTo);
//
//     _branch = widget.initialFilters.branch;
//     _campaign = widget.initialFilters.campaign;
//     _platform = widget.initialFilters.platform;
//     _channel = widget.initialFilters.channel;
//     _leadSource = widget.initialFilters.leadSource;
//     _product = widget.initialFilters.product;
//     _country = widget.initialFilters.country;
//     _state = widget.initialFilters.state;
//     _city = widget.initialFilters.city;
//     _salesTeam = widget.initialFilters.salesTeam;
//     _salesperson = widget.initialFilters.salesperson;
//   }
//
//   @override
//   void dispose() {
//     _dateFromCtrl.dispose();
//     _dateToCtrl.dispose();
//     super.dispose();
//   }
//
//   void _reset() {
//     setState(() {
//       _dateFromCtrl.clear();
//       _dateToCtrl.clear();
//       _branch = 'All branches';
//       _campaign = 'All campaigns';
//       _platform = 'All platforms';
//       _channel = 'All channels';
//       _leadSource = 'All sources';
//       _product = 'All products';
//       _country = 'All countries';
//       _state = 'All states';
//       _city = 'All cities';
//       _salesTeam = 'All teams';
//       _salesperson = 'All salespeople';
//     });
//   }
//
//   void _apply() {
//     final updated = DashboardFilterData(
//       dateFrom: _dateFromCtrl.text.trim(),
//       dateTo: _dateToCtrl.text.trim(),
//       branch: _branch,
//       campaign: _campaign,
//       platform: _platform,
//       channel: _channel,
//       leadSource: _leadSource,
//       product: _product,
//       country: _country,
//       state: _state,
//       city: _city,
//       salesTeam: _salesTeam,
//       salesperson: _salesperson,
//     );
//     widget.onApply(updated);
//     Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.90,
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           // Header Bar wrapped with Expanded to prevent overflows
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: const [
//                       Row(
//                         children: [
//                           Icon(Icons.filter_alt_outlined, size: 14, color: Color(0xFF0D9488)),
//                           SizedBox(width: 4),
//                           Text(
//                             'REFINE DASHBOARD',
//                             style: TextStyle(
//                               fontSize: 10.5,
//                               fontWeight: FontWeight.bold,
//                               letterSpacing: 1.0,
//                               color: Color(0xFF0D9488),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 3),
//                       Text(
//                         'Filter performance',
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
//                       ),
//                       SizedBox(height: 2),
//                       Text(
//                         'Choose dimensions for your marketing report.',
//                         style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   visualDensity: VisualDensity.compact,
//                   padding: EdgeInsets.zero,
//                   icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF94A3B8)),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFE2E8F0)),
//
//           // 2-Column Responsive Form Fields
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Date from'),
//                           _dateField(_dateFromCtrl),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Date to'),
//                           _dateField(_dateToCtrl),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Branch'),
//                           _dropdown(
//                             value: _branch,
//                             items: const ['All branches', 'Noida HQ', 'Bengaluru Hub', 'Mumbai Office'],
//                             onChanged: (v) => setState(() => _branch = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Campaign'),
//                           _dropdown(
//                             value: _campaign,
//                             items: const ['All campaigns', 'Q4 Demand Generation', 'Brand Awareness', 'Diwali Boost'],
//                             onChanged: (v) => setState(() => _campaign = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Platform'),
//                           _dropdown(
//                             value: _platform,
//                             items: const ['All platforms', 'Meta Ads', 'Google Ads', 'LinkedIn Ads', 'Direct'],
//                             onChanged: (v) => setState(() => _platform = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Channel'),
//                           _dropdown(
//                             value: _channel,
//                             items: const ['All channels', 'Search', 'Display', 'Video', 'Social Feed'],
//                             onChanged: (v) => setState(() => _channel = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Lead Source'),
//                           _dropdown(
//                             value: _leadSource,
//                             items: const ['All sources', 'Organic Search', 'Paid Ad', 'Referral', 'Email'],
//                             onChanged: (v) => setState(() => _leadSource = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Product'),
//                           _dropdown(
//                             value: _product,
//                             items: const ['All products', 'Nyxora ERP', 'Bazaar Flow', 'CRM Pro'],
//                             onChanged: (v) => setState(() => _product = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Country'),
//                           _dropdown(
//                             value: _country,
//                             items: const ['All countries', 'India', 'United States', 'UAE', 'Singapore'],
//                             onChanged: (v) => setState(() => _country = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('State'),
//                           _dropdown(
//                             value: _state,
//                             items: const ['All states', 'Delhi NCR', 'Karnataka', 'Maharashtra', 'Jharkhand'],
//                             onChanged: (v) => setState(() => _state = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('City'),
//                           _dropdown(
//                             value: _city,
//                             items: const ['All cities', 'Noida', 'Bengaluru', 'Mumbai', 'Ranchi'],
//                             onChanged: (v) => setState(() => _city = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Sales Team'),
//                           _dropdown(
//                             value: _salesTeam,
//                             items: const ['All teams', 'Enterprise Growth', 'Direct Inbound', 'SME Regional'],
//                             onChanged: (v) => setState(() => _salesTeam = v!),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//
//                 _fieldLabel('Salesperson'),
//                 _dropdown(
//                   value: _salesperson,
//                   items: const ['All salespeople', 'Aniket Sharma', 'Priya Verma', 'Rohan Das'],
//                   onChanged: (v) => setState(() => _salesperson = v!),
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//
//           // Modal Footer Action Bar
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 TextButton.icon(
//                   onPressed: _reset,
//                   icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF64748B)),
//                   label: const Text('Reset filters', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13)),
//                 ),
//                 ElevatedButton(
//                   onPressed: _apply,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF005F60),
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                   child: const Text('Apply filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _fieldLabel(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 5.0),
//       child: Text(
//         label,
//         style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
//       ),
//     );
//   }
//
//   Widget _dropdown({
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return DropdownButtonFormField<String>(
//       isExpanded: true,
//       value: items.contains(value) ? value : items.first,
//       items: items.map((e) {
//         return DropdownMenuItem(
//           value: e,
//           child: Text(
//             e,
//             style: const TextStyle(fontSize: 12.5),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         );
//       }).toList(),
//       onChanged: onChanged,
//       icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
//       decoration: InputDecoration(
//         contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//         filled: true,
//         fillColor: Colors.white,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
//         enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
//         focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
//       ),
//     );
//   }
//
//   Widget _dateField(TextEditingController ctrl) {
//     return TextFormField(
//       controller: ctrl,
//       readOnly: true,
//       style: const TextStyle(fontSize: 12.5),
//       onTap: () async {
//         final picked = await showDatePicker(
//           context: context,
//           initialDate: DateTime.now(),
//           firstDate: DateTime(2024),
//           lastDate: DateTime(2030),
//         );
//         if (picked != null) {
//           ctrl.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
//         }
//       },
//       decoration: InputDecoration(
//         hintText: 'dd-mm-yyyy',
//         hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
//         suffixIcon: const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF64748B)),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//         filled: true,
//         fillColor: Colors.white,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
//         enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
//         focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
//       ),
//     );
//   }
// }

import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/services/location_service.dart';
import 'package:bazaar_flow/attendance/face_scanner_screen.dart';
import 'package:bazaar_flow/home_page/employee_profile/attendance_detail_page.dart';
import 'package:bazaar_flow/home_page/attendance_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Filter Dimensions Model
class DashboardFilterData {
  String dateFrom;
  String dateTo;
  String branch;
  String campaign;
  String platform;
  String channel;
  String leadSource;
  String product;
  String country;
  String state;
  String city;
  String salesTeam;
  String salesperson;

  DashboardFilterData({
    this.dateFrom = '',
    this.dateTo = '',
    this.branch = 'All branches',
    this.campaign = 'All campaigns',
    this.platform = 'All platforms',
    this.channel = 'All channels',
    this.leadSource = 'All sources',
    this.product = 'All products',
    this.country = 'All countries',
    this.state = 'All states',
    this.city = 'All cities',
    this.salesTeam = 'All teams',
    this.salesperson = 'All salespeople',
  });

  int get activeCount {
    int count = 0;
    if (dateFrom.isNotEmpty) count++;
    if (dateTo.isNotEmpty) count++;
    if (branch != 'All branches') count++;
    if (campaign != 'All campaigns') count++;
    if (platform != 'All platforms') count++;
    if (channel != 'All channels') count++;
    if (leadSource != 'All sources') count++;
    if (product != 'All products') count++;
    if (country != 'All countries') count++;
    if (state != 'All states') count++;
    if (city != 'All cities') count++;
    if (salesTeam != 'All teams') count++;
    if (salesperson != 'All salespeople') count++;
    return count;
  }

  void reset() {
    dateFrom = '';
    dateTo = '';
    branch = 'All branches';
    campaign = 'All campaigns';
    platform = 'All platforms';
    channel = 'All channels';
    leadSource = 'All sources';
    product = 'All products';
    country = 'All countries';
    state = 'All states';
    city = 'All cities';
    salesTeam = 'All teams';
    salesperson = 'All salespeople';
  }
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  DashboardFilterData _filters = DashboardFilterData();
  late Future<Map<String, dynamic>?> _dashboardFuture;
  String _selectedReportingPeriod = 'This month';

  // Scroll Controller for Scroll-to-Top button
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  // Attendance State & Daily Lock flags
  final AttendanceService _attendanceService = AttendanceService();
  bool _hasPunchedInToday = false;
  bool _hasPunchedOutToday = false;
  String? _lastAction;
  String? _attendanceTime;
  String? _attendanceDate;
  String? _attendanceLocation;

  @override
  void initState() {
    super.initState();
    _attendanceService.addListener(_syncAttendanceStateFromService);
    _loadDashboardData();
    _loadAttendanceState();
    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  void _syncAttendanceStateFromService() {
    if (!mounted) return;
    final hasPunchedOutToday = _attendanceService.isShiftCompletedLocked;
    final hasPunchedInToday =
        _attendanceService.isPunchedIn || hasPunchedOutToday;
    final lastAction = hasPunchedOutToday
        ? 'Punch Out'
        : hasPunchedInToday
        ? 'Punch In'
        : null;

    final String serviceLoc = _attendanceService.currentAddress;
    if (serviceLoc.isNotEmpty &&
        serviceLoc != 'Fetching GPS location...' &&
        serviceLoc != 'null') {
      _attendanceLocation = serviceLoc;
    }

    if (_attendanceService.punchInFormattedTime != '--:--') {
      _attendanceTime = _attendanceService.punchInFormattedTime;
    }

    setState(() {
      _hasPunchedInToday = hasPunchedInToday;
      _hasPunchedOutToday = hasPunchedOutToday;
      _lastAction = lastAction;
      if (!hasPunchedInToday) {
        _attendanceTime = null;
        _attendanceDate = null;
        _attendanceLocation = null;
      }
    });
  }

  Future<void> _saveAttendanceState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month}-${now.day}';
      await prefs.setString('att_date_key', todayKey);
      await prefs.setBool('att_punched_in', _hasPunchedInToday);
      await prefs.setBool('att_punched_out', _hasPunchedOutToday);
      if (_lastAction != null) {
        await prefs.setString('att_last_action', _lastAction!);
      }
      if (_attendanceTime != null) {
        await prefs.setString('att_time', _attendanceTime!);
      }
      if (_attendanceDate != null) {
        await prefs.setString('att_date', _attendanceDate!);
      }
      if (_attendanceLocation != null) {
        await prefs.setString('att_loc', _attendanceLocation!);
      }
    } catch (_) {}
  }

  Future<void> _loadAttendanceState() async {
    try {
      final attService = AttendanceService();
      await attService.syncAttendanceWithServer();

      if (attService.currentAddress == 'Fetching GPS location...' ||
          attService.currentAddress.isEmpty) {
        attService.refreshAccurateLocation();
      }

      if (mounted) {
        setState(() {
          _hasPunchedInToday =
              attService.isPunchedIn || attService.isShiftCompletedLocked;
          _hasPunchedOutToday = attService.isShiftCompletedLocked;
          if (attService.isShiftCompletedLocked) {
            _lastAction = 'Punch Out';
          } else if (attService.isPunchedIn) {
            _lastAction = 'Punch In';
          } else {
            _lastAction = null;
          }
          if (attService.punchInFormattedTime != '--:--') {
            _attendanceTime = attService.punchInFormattedTime;
          }
          if (attService.currentAddress.isNotEmpty &&
              attService.currentAddress != 'Fetching GPS location...' &&
              attService.currentAddress != 'null') {
            _attendanceLocation = attService.currentAddress;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading attendance state in dashboard: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _attendanceService.removeListener(_syncAttendanceStateFromService);
    super.dispose();
  }

  void _loadDashboardData() {
    _dashboardFuture = ApiService.getDashboardData();
  }

  void _openFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterPerformanceModal(
        initialFilters: _filters,
        onApply: (applied) {
          setState(() {
            _filters = applied;
          });
        },
      ),
    );
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  String _formatTime(DateTime dt) {
    int hour = dt.hour;
    String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    String h = hour.toString().padLeft(2, '0');
    String m = dt.minute.toString().padLeft(2, '0');
    String s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s $period';
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    String day = dt.day.toString().padLeft(2, '0');
    String month = months[dt.month - 1];
    return '$day $month ${dt.year}';
  }

  void _handleAttendanceToggle() async {
    await _attendanceService.refreshForCurrentDate();
    if (!mounted) return;
    _syncAttendanceStateFromService();
    if (_attendanceService.isShiftCompletedLocked) return;

    final isPunchIn = !_attendanceService.isPunchedIn;
    if (_hasPunchedOutToday) return;

    final actionName = isPunchIn ? 'Punch In' : 'Punch Out';
    final apiActionKey = isPunchIn ? 'checkin' : 'checkout';

    // Request GPS permission early if needed
    await LocationService.ensurePermission();
    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FaceScannerScreen(actionTitle: actionName),
      ),
    );

    if (result == null) return;
    bool isVerified = false;
    String? imagePath;
    if (result is bool) {
      isVerified = result;
    } else if (result is Map) {
      isVerified = result['isVerified'] == true || result['success'] == true;
      imagePath = result['imagePath']?.toString();
    }

    if (!isVerified) return;

    // Show loading progress dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFF0F3966)),
                const SizedBox(height: 16),
                Text(
                  'Recording $actionName...',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F3966),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fetching GPS location & verifying face scan...',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Fetch device GPS coordinates and reverse-geocoded address
    final AttendanceLocation loc = await LocationService.getCurrentLocation();
    final double latitude = loc.latitude;
    final double longitude = loc.longitude;
    const int attendanceId = 123;
    final String remarks = loc.remarks;

    final response = await ApiService.markAttendance(
      action: apiActionKey,
      latitude: latitude,
      longitude: longitude,
      attendanceId: attendanceId,
      remarks: remarks,
      biometricImagePath: imagePath,
      faceSimilarity: 0.95,
      deviceId: 'mobile-app',
    );

    // Dismiss loading progress
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    final bool isSuccess =
        response != null &&
        (response['success'] == true ||
            response['statusCode'] == 201 ||
            response['statusCode'] == 200);

    if (isSuccess) {
      final now = DateTime.now();
      final timeStr = _formatTime(now);
      final dateStr = _formatDate(now);
      final locationStr = loc.address;

      setState(() {
        if (isPunchIn && !_attendanceService.isPunchedIn) {
          _hasPunchedInToday = true;
          _lastAction = 'Punch In';
          _attendanceTime = timeStr;
          _attendanceDate = dateStr;
          _attendanceLocation = locationStr;
          _attendanceService.executePunchIn();
        } else if (!isPunchIn && _attendanceService.isPunchedIn) {
          _hasPunchedOutToday = true;
          _lastAction = 'Punch Out';
          _attendanceTime = timeStr;
          _attendanceDate = dateStr;
          _attendanceLocation = locationStr;
          _attendanceService.executePunchOut();
        }
      });

      _saveAttendanceState();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF2DD4BF),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    response['message']?.toString() ??
                        'Successfully recorded $_lastAction with backend sync!',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF065F46),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } else {
      final errorMsg =
          response?['message']?.toString() ??
          'Failed to record attendance. Please keep face visible and retry.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    errorMsg,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildAttendanceHeaderBar(),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>?>(
              future: _dashboardFuture,
              builder: (context, snapshot) {
                Map<String, dynamic> metrics = {
                  'totalSpend': 0,
                  'leads': 0,
                  'qualifiedLeads': 0,
                  'opportunities': 0,
                  'sales': 0,
                  'revenue': 0,
                  'pendingLeads': 0,
                  'campaignsRunning': 0,
                  'pipelineValue': 0,
                  'costPerLead': 0,
                  'costPerQualifiedLead': 0,
                  'customerAcquisitionCost': 0,
                  'conversionRate': 0,
                  'roas': 0,
                  'roi': 0,
                };

                if (snapshot.hasData &&
                    snapshot.data != null &&
                    snapshot.data!['success'] == true) {
                  metrics = snapshot.data!['data'] ?? metrics;
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _loadDashboardData();
                    });
                  },
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Section with Reporting Period Selector
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(
                                      Icons.campaign_outlined,
                                      size: 16,
                                      color: Color(0xFF0D9488),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'GROWTH INTELLIGENCE',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.1,
                                        color: Color(0xFF0D9488),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Marketing Dashboard',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Measure the full journey from campaign spend to revenue and return.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.white,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                  ),
                                  builder: (context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Select Reporting Period',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            ...[
                                              'This month',
                                              'Last month',
                                              'This quarter',
                                              'This year',
                                            ].map((period) {
                                              return ListTile(
                                                title: Text(
                                                  period,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                trailing:
                                                    _selectedReportingPeriod ==
                                                        period
                                                    ? const Icon(
                                                        Icons.check,
                                                        color: Color(
                                                          0xFF005F60,
                                                        ),
                                                      )
                                                    : null,
                                                onTap: () {
                                                  setState(() {
                                                    _selectedReportingPeriod =
                                                        period;
                                                    _loadDashboardData();
                                                  });
                                                  Navigator.pop(context);
                                                },
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 13,
                                      color: Color(0xFF0D9488),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Reporting period: ',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    Text(
                                      _selectedReportingPeriod,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: Color(0xFF64748B),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Dashboard Filters Bar
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6FFFA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.filter_alt_outlined,
                                  size: 18,
                                  color: Color(0xFF0D9488),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 2,
                                      children: [
                                        const Text(
                                          'Dashboard filters',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Text(
                                            '${_filters.activeCount} active',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Refine the data shown across your marketing dashboard',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: _openFilterModal,
                                icon: const Icon(
                                  Icons.filter_alt_outlined,
                                  size: 15,
                                ),
                                label: const Text(
                                  'Open filters',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tealColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Marketing Performance Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              'Marketing performance',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              'Live • Synced',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 6 Performance Metric Cards
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildMetricCard(
                                'Total Spend',
                                '₹${metrics['totalSpend']}',
                                Icons.attach_money_rounded,
                                const Color(0xFFF97316),
                                const Color(0xFFFFF7ED),
                              ),
                              const SizedBox(width: 12),
                              _buildMetricCard(
                                'Leads Generated',
                                '${metrics['leads']}',
                                Icons.people_outline_rounded,
                                const Color(0xFF3B82F6),
                                const Color(0xFFEFF6FF),
                              ),
                              const SizedBox(width: 12),
                              _buildMetricCard(
                                'Qualified Leads',
                                '${metrics['qualifiedLeads']}',
                                Icons.adjust_rounded,
                                const Color(0xFF0D9488),
                                const Color(0xFFF0FDFA),
                              ),
                              const SizedBox(width: 12),
                              _buildMetricCard(
                                'Opportunities',
                                '${metrics['opportunities']}',
                                Icons.bar_chart_rounded,
                                const Color(0xFF8B5CF6),
                                const Color(0xFFF5F3FF),
                              ),
                              const SizedBox(width: 12),
                              _buildMetricCard(
                                'Sales',
                                '${metrics['sales']}',
                                Icons.trending_up_rounded,
                                const Color(0xFF10B981),
                                const Color(0xFFECFDF5),
                              ),
                              const SizedBox(width: 12),
                              _buildMetricCard(
                                'Revenue',
                                '₹${metrics['revenue']}',
                                Icons.attach_money_rounded,
                                const Color(0xFF10B981),
                                const Color(0xFFECFDF5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Efficiency & Return + Lifecycle Pulse
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth > 850;
                            return Flex(
                              direction: isWide
                                  ? Axis.horizontal
                                  : Axis.vertical,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: isWide ? 6 : 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Text(
                                              'Efficiency & return',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                            Icon(
                                              Icons.north_east_rounded,
                                              size: 18,
                                              color: Color(0xFF0D9488),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'Unit economics for the selected view',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            _buildUnitCard(
                                              'Cost Per Lead',
                                              '₹${metrics['costPerLead']}',
                                              'Spend / generated leads',
                                            ),
                                            const SizedBox(width: 8),
                                            _buildUnitCard(
                                              'Cost Per Qualified Lead',
                                              '₹${metrics['costPerQualifiedLead']}',
                                              'Spend / qualified leads',
                                            ),
                                            const SizedBox(width: 8),
                                            _buildUnitCard(
                                              'Acquisition Cost',
                                              '₹${metrics['customerAcquisitionCost']}',
                                              'Spend / sales',
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            _buildUnitCard(
                                              'Conversion Rate',
                                              '${metrics['conversionRate']}%',
                                              'Leads converted to sales',
                                            ),
                                            const SizedBox(width: 8),
                                            _buildUnitCard(
                                              'ROAS',
                                              '${metrics['roas']}x',
                                              'Revenue / marketing spend',
                                            ),
                                            const SizedBox(width: 8),
                                            _buildUnitCard(
                                              'ROI',
                                              '${metrics['roi']}%',
                                              'Return after marketing spend',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!isWide)
                                  const SizedBox(height: 16)
                                else
                                  const SizedBox(width: 16),
                                Expanded(
                                  flex: isWide ? 4 : 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF060D1A),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Text(
                                              'Lifecycle pulse',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Icon(
                                              Icons.north_east_rounded,
                                              size: 18,
                                              color: Colors.white54,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'What needs attention now',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        _buildLifecycleTile(
                                          icon: Icons.people_outline_rounded,
                                          title: 'Pending Leads',
                                          value: '${metrics['pendingLeads']}',
                                          sub: 'Need follow-up',
                                        ),
                                        const SizedBox(height: 10),
                                        _buildLifecycleTile(
                                          icon: Icons.campaign_outlined,
                                          title: 'Campaigns Running',
                                          value:
                                              '${metrics['campaignsRunning']}',
                                          sub: 'Across all platforms',
                                        ),
                                        const SizedBox(height: 10),
                                        _buildLifecycleTile(
                                          icon: Icons.trending_up_rounded,
                                          title: 'Pipeline Value',
                                          value: '₹${metrics['pipelineValue']}',
                                          sub: 'Open opportunities',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
              mini: true,
              backgroundColor: const Color(0xFF005F60),
              foregroundColor: Colors.white,
              elevation: 4,
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward_rounded, size: 20),
            )
          : null,
    );
  }

  Widget _buildAttendanceHeaderBar() {
    String buttonText = 'Punch In';
    Color buttonColor = const Color(0xFF0D9488);
    bool isButtonEnabled = true;

    if (_hasPunchedInToday && !_hasPunchedOutToday) {
      buttonText = 'Punch Out';
      buttonColor = const Color(0xFFDC2626);
    } else if (_hasPunchedInToday && _hasPunchedOutToday) {
      buttonText = 'Completed Today';
      buttonColor = const Color(0xFF64748B);
      isButtonEnabled = false;
    }

    // Build clean location string (stripping any "null", "biometric", or extra prefixes)
    String cleanLocation = '';
    final candidateLocs = [
      _attendanceLocation,
      _attendanceService.currentAddress,
    ];

    for (final loc in candidateLocs) {
      if (loc != null && loc.trim().isNotEmpty) {
        final trimmed = loc.trim();
        if (trimmed != 'null' &&
            trimmed != 'Fetching GPS location...' &&
            !trimmed.toLowerCase().contains('biometric') &&
            !trimmed.toLowerCase().contains('verified!')) {
          cleanLocation = trimmed;
          break;
        }
      }
    }

    if (cleanLocation.isEmpty) {
      if (_attendanceService.currentPosition != null) {
        cleanLocation =
            'GPS: ${_attendanceService.currentPosition!.latitude.toStringAsFixed(4)}, ${_attendanceService.currentPosition!.longitude.toStringAsFixed(4)}';
      } else {
        cleanLocation = 'Fetching location...';
        _attendanceService.refreshAccurateLocation();
      }
    }

    final String displayTime =
        (_attendanceTime != null &&
            _attendanceTime!.trim().isNotEmpty &&
            _attendanceTime != 'null' &&
            _attendanceTime != '--:--')
        ? _attendanceTime!.trim()
        : (_attendanceService.punchInFormattedTime != '--:--')
        ? _attendanceService.punchInFormattedTime
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F6FE),
        border: Border(bottom: BorderSide(color: Color(0xFFD4E4FC))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AttendanceDetailPage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(6),
              child: _lastAction != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _lastAction == 'Punch In'
                                  ? Icons.login_rounded
                                  : Icons.logout_rounded,
                              size: 14,
                              color: _lastAction == 'Punch In'
                                  ? const Color(0xFF0D9488)
                                  : const Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                displayTime.isNotEmpty
                                    ? '$_lastAction: $displayTime'
                                    : '$_lastAction',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _lastAction == 'Punch In'
                                      ? const Color(0xFF065F46)
                                      : const Color(0xFF991B1B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 12,
                              color: Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cleanLocation,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF334155),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: const [
                            Expanded(
                              child: Text(
                                'No attendance marked today',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 12,
                              color: Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cleanLocation,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF475569),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: isButtonEnabled ? _handleAttendanceToggle : null,
            icon: Icon(
              _hasPunchedInToday
                  ? Icons.fingerprint_rounded
                  : Icons.camera_alt_rounded,
              size: 15,
            ),
            label: Text(
              buttonText,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFCBD5E1),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitCard(String title, String value, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLifecycleTile({
    required IconData icon,
    required String title,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Colors.white70),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

// 13-Dimension Filter Modal with Fixed Constraint Overflow Handling
class _FilterPerformanceModal extends StatefulWidget {
  final DashboardFilterData initialFilters;
  final ValueChanged<DashboardFilterData> onApply;

  const _FilterPerformanceModal({
    required this.initialFilters,
    required this.onApply,
  });

  @override
  State<_FilterPerformanceModal> createState() =>
      _FilterPerformanceModalState();
}

class _FilterPerformanceModalState extends State<_FilterPerformanceModal> {
  late TextEditingController _dateFromCtrl;
  late TextEditingController _dateToCtrl;

  late String _branch;
  late String _campaign;
  late String _platform;
  late String _channel;
  late String _leadSource;
  late String _product;
  late String _country;
  late String _state;
  late String _city;
  late String _salesTeam;
  late String _salesperson;

  @override
  void initState() {
    super.initState();
    _dateFromCtrl = TextEditingController(text: widget.initialFilters.dateFrom);
    _dateToCtrl = TextEditingController(text: widget.initialFilters.dateTo);

    _branch = widget.initialFilters.branch;
    _campaign = widget.initialFilters.campaign;
    _platform = widget.initialFilters.platform;
    _channel = widget.initialFilters.channel;
    _leadSource = widget.initialFilters.leadSource;
    _product = widget.initialFilters.product;
    _country = widget.initialFilters.country;
    _state = widget.initialFilters.state;
    _city = widget.initialFilters.city;
    _salesTeam = widget.initialFilters.salesTeam;
    _salesperson = widget.initialFilters.salesperson;
  }

  @override
  void dispose() {
    _dateFromCtrl.dispose();
    _dateToCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _dateFromCtrl.clear();
      _dateToCtrl.clear();
      _branch = 'All branches';
      _campaign = 'All campaigns';
      _platform = 'All platforms';
      _channel = 'All channels';
      _leadSource = 'All sources';
      _product = 'All products';
      _country = 'All countries';
      _state = 'All states';
      _city = 'All cities';
      _salesTeam = 'All teams';
      _salesperson = 'All salespeople';
    });
  }

  void _apply() {
    final updated = DashboardFilterData(
      dateFrom: _dateFromCtrl.text.trim(),
      dateTo: _dateToCtrl.text.trim(),
      branch: _branch,
      campaign: _campaign,
      platform: _platform,
      channel: _channel,
      leadSource: _leadSource,
      product: _product,
      country: _country,
      state: _state,
      city: _city,
      salesTeam: _salesTeam,
      salesperson: _salesperson,
    );
    widget.onApply(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final availableHeight = MediaQuery.of(context).size.height - bottomInset;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: availableHeight * 0.90,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Row(
                          children: [
                            Icon(
                              Icons.filter_alt_outlined,
                              size: 14,
                              color: Color(0xFF0D9488),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'REFINE DASHBOARD',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                color: Color(0xFF0D9488),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Filter performance',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Choose dimensions for your marketing report.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: Color(0xFF94A3B8),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Date from'),
                            _dateField(_dateFromCtrl),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Date to'),
                            _dateField(_dateToCtrl),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Branch'),
                            _dropdown(
                              value: _branch,
                              items: const [
                                'All branches',
                                'Noida HQ',
                                'Bengaluru Hub',
                                'Mumbai Office',
                              ],
                              onChanged: (v) => setState(() => _branch = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Campaign'),
                            _dropdown(
                              value: _campaign,
                              items: const [
                                'All campaigns',
                                'Q4 Demand Generation',
                                'Brand Awareness',
                                'Diwali Boost',
                              ],
                              onChanged: (v) => setState(() => _campaign = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Platform'),
                            _dropdown(
                              value: _platform,
                              items: const [
                                'All platforms',
                                'Meta Ads',
                                'Google Ads',
                                'LinkedIn Ads',
                                'Direct',
                              ],
                              onChanged: (v) => setState(() => _platform = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Channel'),
                            _dropdown(
                              value: _channel,
                              items: const [
                                'All channels',
                                'Search',
                                'Display',
                                'Video',
                                'Social Feed',
                              ],
                              onChanged: (v) => setState(() => _channel = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Lead Source'),
                            _dropdown(
                              value: _leadSource,
                              items: const [
                                'All sources',
                                'Organic Search',
                                'Paid Ad',
                                'Referral',
                                'Email',
                              ],
                              onChanged: (v) =>
                                  setState(() => _leadSource = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Product'),
                            _dropdown(
                              value: _product,
                              items: const [
                                'All products',
                                'Nyxora ERP',
                                'Bazaar Flow',
                                'CRM Pro',
                              ],
                              onChanged: (v) => setState(() => _product = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Country'),
                            _dropdown(
                              value: _country,
                              items: const [
                                'All countries',
                                'India',
                                'United States',
                                'UAE',
                                'Singapore',
                              ],
                              onChanged: (v) => setState(() => _country = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('State'),
                            _dropdown(
                              value: _state,
                              items: const [
                                'All states',
                                'Delhi NCR',
                                'Karnataka',
                                'Maharashtra',
                                'Jharkhand',
                              ],
                              onChanged: (v) => setState(() => _state = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('City'),
                            _dropdown(
                              value: _city,
                              items: const [
                                'All cities',
                                'Noida',
                                'Bengaluru',
                                'Mumbai',
                                'Ranchi',
                              ],
                              onChanged: (v) => setState(() => _city = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Sales Team'),
                            _dropdown(
                              value: _salesTeam,
                              items: const [
                                'All teams',
                                'Enterprise Growth',
                                'Direct Inbound',
                                'SME Regional',
                              ],
                              onChanged: (v) => setState(() => _salesTeam = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Salesperson'),
                  _dropdown(
                    value: _salesperson,
                    items: const [
                      'All salespeople',
                      'Aniket Sharma',
                      'Priya Verma',
                      'Rohan Das',
                    ],
                    onChanged: (v) => setState(() => _salesperson = v!),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                    label: const Text(
                      'Reset filters',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005F60),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Apply filters',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: items.contains(value) ? value : items.first,
      items: items.map((e) {
        return DropdownMenuItem(
          value: e,
          child: Text(
            e,
            style: const TextStyle(fontSize: 12.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 18,
        color: Color(0xFF64748B),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
        ),
      ),
    );
  }

  Widget _dateField(TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      readOnly: true,
      style: const TextStyle(fontSize: 12.5),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2024),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          ctrl.text =
              '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
        }
      },
      decoration: InputDecoration(
        hintText: 'dd-mm-yyyy',
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        suffixIcon: const Icon(
          Icons.calendar_today_outlined,
          size: 15,
          color: Color(0xFF64748B),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
        ),
      ),
    );
  }
}

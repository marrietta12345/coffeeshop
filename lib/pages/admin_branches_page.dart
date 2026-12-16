import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/top_banner.dart';

/// Branch approval management page for administrators
class AdminBranchesPage extends StatefulWidget {
  const AdminBranchesPage({super.key});

  @override
  State<AdminBranchesPage> createState() => _AdminBranchesPageState();
}

class _AdminBranchesPageState extends State<AdminBranchesPage> {
  String _statusFilter = 'pending';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header and filters
        Container(
          padding: const EdgeInsets.all(24),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Coffee Shop Branches',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Review and approve coffee shop branch submissions',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              // Status filter chips
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('Pending', 'pending'),
                  _buildFilterChip('Approved', 'approved'),
                  _buildFilterChip('Rejected', 'rejected'),
                  _buildFilterChip('All', 'all'),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Branches list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _getBranchesStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.store_outlined,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No branches found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return _buildBranchCard(doc);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Stream<QuerySnapshot> _getBranchesStream() {
    Query query = FirebaseFirestore.instance.collection('shops');

    if (_statusFilter != 'all') {
      query = query.where('status', isEqualTo: _statusFilter);
    }

    return query.orderBy('submittedAt', descending: true).snapshots();
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _statusFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _statusFilter = value;
          });
        }
      },
      selectedColor: AppColors.primaryBrown.withOpacity(0.2),
      checkmarkColor: AppColors.primaryBrown,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryBrown : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildBranchCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final name = data['name'] as String? ?? 'Unnamed Shop';
    final address = data['address'] as String? ?? 'No address';
    final status = data['status'] as String? ?? 'pending';
    final submittedAt = data['submittedAt'] as Timestamp?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status).withOpacity(0.2),
          child: Icon(
            Icons.store,
            color: _getStatusColor(status),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(address),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildStatusBadge(status),
                const SizedBox(width: 8),
                if (submittedAt != null)
                  Text(
                    'Submitted: ${_formatDate(submittedAt.toDate())}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ],
        ),
        trailing: status == 'pending'
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => _approveBranch(doc.id, name),
                    tooltip: 'Approve',
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _rejectBranch(doc.id, name),
                    tooltip: 'Reject',
                  ),
                ],
              )
            : IconButton(
                icon: const Icon(Icons.visibility),
                onPressed: () => _viewBranchDetails(doc),
                tooltip: 'View Details',
              ),
        onTap: () => _viewBranchDetails(doc),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _approveBranch(String branchId, String branchName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Branch'),
        content: Text('Approve "$branchName"? It will become visible on the public map.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance.collection('shops').doc(branchId).update({
        'status': 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      if (mounted) {
        showTopBanner(context, 'Branch approved successfully!', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        showTopBanner(context, 'Failed to approve branch', isSuccess: false);
      }
    }
  }

  Future<void> _rejectBranch(String branchId, String branchName) async {
    final reasonController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Branch'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject "$branchName"?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance.collection('shops').doc(branchId).update({
        'status': 'rejected',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
        'rejectionReason': reasonController.text.trim(),
      });

      if (mounted) {
        showTopBanner(context, 'Branch rejected', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        showTopBanner(context, 'Failed to reject branch', isSuccess: false);
      }
    }
  }

  void _viewBranchDetails(DocumentSnapshot doc) {
    // TODO: Implement detailed branch view
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Branch Details'),
        content: const Text('Detailed view coming soon'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

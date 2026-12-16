import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../widgets/top_banner.dart';

/// Owner account approval page for administrators
class AdminOwnersPage extends StatefulWidget {
  const AdminOwnersPage({super.key});

  @override
  State<AdminOwnersPage> createState() => _AdminOwnersPageState();
}

class _AdminOwnersPageState extends State<AdminOwnersPage> {
  String _statusFilter = 'pending_approval';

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
                'Coffee Shop Owner Accounts',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBrown,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Review and approve coffee shop owner registrations',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              // Status filter chips
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('Pending Approval', 'pending_approval'),
                  _buildFilterChip('Approved', 'approved'),
                  _buildFilterChip('Rejected', 'rejected'),
                  _buildFilterChip('All', 'all'),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Owners list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _getOwnersStream(),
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
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No owner accounts found',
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
                  return _buildOwnerCard(doc);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Stream<QuerySnapshot> _getOwnersStream() {
    Query query = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'owner');

    if (_statusFilter != 'all') {
      query = query.where('status', isEqualTo: _statusFilter);
    }

    return query.orderBy('createdAt', descending: true).snapshots();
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

  Widget _buildOwnerCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final fullName = data['fullName'] as String? ?? 'Unknown';
    final email = data['email'] as String? ?? 'No email';
    final shopName = data['shopName'] as String? ?? 'No shop name';
    final phoneNumber = data['phoneNumber'] as String? ?? 'No phone';
    final status = data['status'] as String? ?? 'pending_approval';
    final createdAt = data['createdAt'] as Timestamp?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status).withOpacity(0.2),
          child: Icon(
            Icons.person,
            color: _getStatusColor(status),
          ),
        ),
        title: Text(
          fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Shop: $shopName'),
            Text('Email: $email'),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildStatusBadge(status),
                const SizedBox(width: 8),
                if (createdAt != null)
                  Text(
                    'Registered: ${_formatDate(createdAt.toDate())}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ],
        ),
        trailing: status == 'pending_approval'
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => _approveOwner(doc.id, fullName),
                    tooltip: 'Approve',
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _rejectOwner(doc.id, fullName),
                    tooltip: 'Reject',
                  ),
                ],
              )
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Phone', phoneNumber),
                _buildDetailRow('Email', email),
                _buildDetailRow('Shop Name', shopName),
                if (data['address'] != null)
                  _buildDetailRow('Address', data['address'] as String),
                if (data['rejectionReason'] != null)
                  _buildDetailRow(
                    'Rejection Reason',
                    data['rejectionReason'] as String,
                    isError: true,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isError ? Colors.red : Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isError ? Colors.red : Colors.grey.shade800,
              ),
            ),
          ),
        ],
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
        _getStatusLabel(status),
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
      case 'pending_approval':
      default:
        return Colors.orange;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'APPROVED';
      case 'rejected':
        return 'REJECTED';
      case 'pending_approval':
      default:
        return 'PENDING';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _approveOwner(String ownerId, String ownerName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Owner Account'),
        content: Text(
            'Approve "$ownerName"? They will be able to access the owner dashboard and submit coffee shops.'),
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
      await FirebaseFirestore.instance.collection('users').doc(ownerId).update({
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      // Log the approval
      await FirebaseFirestore.instance.collection('admin_audit_logs').add({
        'adminId': FirebaseAuth.instance.currentUser?.uid,
        'email': FirebaseAuth.instance.currentUser?.email,
        'timestamp': FieldValue.serverTimestamp(),
        'actionType': 'approve_owner',
        'resourceType': 'owner_account',
        'resourceId': ownerId,
        'details': {'ownerName': ownerName},
      });

      if (mounted) {
        showTopBanner(context, 'Owner account approved successfully!',
            isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        showTopBanner(context, 'Failed to approve owner account',
            isSuccess: false);
      }
    }
  }

  Future<void> _rejectOwner(String ownerId, String ownerName) async {
    final reasonController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Owner Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject "$ownerName"? They will not be able to access the owner dashboard.'),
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
      await FirebaseFirestore.instance.collection('users').doc(ownerId).update({
        'status': 'rejected',
        'rejectedAt': FieldValue.serverTimestamp(),
        'rejectedBy': FirebaseAuth.instance.currentUser?.uid,
        'rejectionReason': reasonController.text.trim(),
      });

      // Log the rejection
      await FirebaseFirestore.instance.collection('admin_audit_logs').add({
        'adminId': FirebaseAuth.instance.currentUser?.uid,
        'email': FirebaseAuth.instance.currentUser?.email,
        'timestamp': FieldValue.serverTimestamp(),
        'actionType': 'reject_owner',
        'resourceType': 'owner_account',
        'resourceId': ownerId,
        'details': {
          'ownerName': ownerName,
          'reason': reasonController.text.trim()
        },
      });

      if (mounted) {
        showTopBanner(context, 'Owner account rejected', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        showTopBanner(context, 'Failed to reject owner account',
            isSuccess: false);
      }
    }
  }
}

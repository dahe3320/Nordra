import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_colors.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/presentation/provider/contractor_provider.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/widgets/custom_app_bar.dart';

class ContractorsHomeScreen extends ConsumerWidget {
  const ContractorsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contractors = ref.watch(contractorsProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Contractors Team',
      ),
      body: contractors.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: contractors.length,
              itemBuilder: (context, index) {
                final contractor = contractors[index];
                return _buildContractorCard(context, ref, contractor);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddContractorDialog(context, ref),
        label: Row(
          children: [
            Text(
              'Add Contractor',
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.person_add, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.deepTeal.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.deepTeal,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.engineering,
              size: 80,
              color: AppColors.deepTeal,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Contractors Yet!',
            style: GoogleFonts.rubik(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Build your team of contractors.\nTap the button below to add your first contractor.',
              textAlign: TextAlign.center,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary.withOpacity(0.9),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractorCard(
      BuildContext context, WidgetRef ref, Contractor contractor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.architecturalBeige, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showContractorDetailsDialog(context, ref, contractor),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Role Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softTeal.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      Contractor.getRoleIcon(contractor.role),
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contractor.name,
                          style: GoogleFonts.rubik(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepTeal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          contractor.role,
                          style: GoogleFonts.rubik(
                            fontSize: 14,
                            color: AppColors.architecturalBeige,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon:
                        const Icon(Icons.more_vert, color: AppColors.deepTeal),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditContractorDialog(context, ref, contractor);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, ref, contractor);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit,
                                size: 20, color: AppColors.deepTeal),
                            const SizedBox(width: 12),
                            Text('Edit', style: GoogleFonts.rubik()),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete,
                                size: 20, color: AppColors.coralRed),
                            const SizedBox(width: 12),
                            Text('Delete', style: GoogleFonts.rubik()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              if (contractor.phone != null || contractor.email != null) ...[
                if (contractor.phone != null)
                  Row(
                    children: [
                      const Icon(Icons.phone,
                          size: 16, color: AppColors.mediumGray),
                      const SizedBox(width: 8),
                      Text(
                        contractor.phone!,
                        style: GoogleFonts.rubik(
                          fontSize: 14,
                          color: AppColors.darkGray,
                        ),
                      ),
                    ],
                  ),
                if (contractor.phone != null && contractor.email != null)
                  const SizedBox(height: 6),
                if (contractor.email != null)
                  Row(
                    children: [
                      const Icon(Icons.email,
                          size: 16, color: AppColors.mediumGray),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          contractor.email!,
                          style: GoogleFonts.rubik(
                            fontSize: 14,
                            color: AppColors.darkGray,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
              ],
              if (contractor.company != null) ...[
                Row(
                  children: [
                    const Icon(Icons.business,
                        size: 16, color: AppColors.mediumGray),
                    const SizedBox(width: 8),
                    Text(
                      contractor.company!,
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: AppColors.darkGray,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  const Icon(Icons.work, size: 16, color: AppColors.softTeal),
                  const SizedBox(width: 8),
                  Text(
                    '${contractor.assignedProjectIds.length} active project${contractor.assignedProjectIds.length != 1 ? 's' : ''}',
                    style: GoogleFonts.rubik(
                      fontSize: 13,
                      color: AppColors.softTeal,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (contractor.hourlyRate != null) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.architecturalBeige.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '\$${contractor.hourlyRate!.toStringAsFixed(0)}/hr',
                        style: GoogleFonts.rubik(
                          fontSize: 13,
                          color: AppColors.architecturalBeige,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddContractorDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _ContractorDialog(ref: ref),
    );
  }

  void _showEditContractorDialog(
      BuildContext context, WidgetRef ref, Contractor contractor) {
    showDialog(
      context: context,
      builder: (context) => _ContractorDialog(ref: ref, contractor: contractor),
    );
  }

  void _showContractorDetailsDialog(
      BuildContext context, WidgetRef ref, Contractor contractor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(
              Contractor.getRoleIcon(contractor.role),
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contractor.name,
                    style: GoogleFonts.rubik(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    contractor.role,
                    style: GoogleFonts.rubik(
                      fontSize: 14,
                      color: AppColors.architecturalBeige,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (contractor.company != null)
                _buildDetailRow(Icons.business, 'Company', contractor.company!),
              if (contractor.phone != null)
                _buildDetailRow(Icons.phone, 'Phone', contractor.phone!),
              if (contractor.email != null)
                _buildDetailRow(Icons.email, 'Email', contractor.email!),
              if (contractor.hourlyRate != null)
                _buildDetailRow(Icons.attach_money, 'Hourly Rate',
                    '\$${contractor.hourlyRate!.toStringAsFixed(2)}'),
              _buildDetailRow(
                Icons.work,
                'Projects',
                '${contractor.assignedProjectIds.length} active',
              ),
              if (contractor.notes != null && contractor.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Notes:',
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepTeal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  contractor.notes!,
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    color: AppColors.darkGray,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.rubik()),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _showEditContractorDialog(context, ref, contractor);
            },
            icon: const Icon(Icons.edit, size: 18),
            label: Text('Edit', style: GoogleFonts.rubik()),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.mediumGray),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.rubik(
                    fontSize: 12,
                    color: AppColors.mediumGray,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    color: AppColors.darkGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, WidgetRef ref, Contractor contractor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: AppColors.coralRed),
            const SizedBox(width: 12),
            Text('Delete Contractor?', style: GoogleFonts.rubik()),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${contractor.name}? This action cannot be undone.',
          style: GoogleFonts.rubik(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.rubik()),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(contractorsProvider.notifier)
                  .deleteContractor(contractor.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${contractor.name} deleted'),
                  backgroundColor: AppColors.coralRed,
                ),
              );
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
            child: Text('Delete', style: GoogleFonts.rubik()),
          ),
        ],
      ),
    );
  }
}

class _ContractorDialog extends StatefulWidget {
  final WidgetRef ref;
  final Contractor? contractor;

  const _ContractorDialog({required this.ref, this.contractor});

  @override
  State<_ContractorDialog> createState() => _ContractorDialogState();
}

class _ContractorDialogState extends State<_ContractorDialog> {
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController companyController;
  late TextEditingController hourlyRateController;
  late TextEditingController notesController;
  String selectedRole = 'General Contractor';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contractor?.name ?? '');
    phoneController =
        TextEditingController(text: widget.contractor?.phone ?? '');
    emailController =
        TextEditingController(text: widget.contractor?.email ?? '');
    companyController =
        TextEditingController(text: widget.contractor?.company ?? '');
    hourlyRateController = TextEditingController(
      text: widget.contractor?.hourlyRate?.toString() ?? '',
    );
    notesController =
        TextEditingController(text: widget.contractor?.notes ?? '');
    selectedRole = widget.contractor?.role ?? 'General Contractor';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    companyController.dispose();
    hourlyRateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.contractor != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.deepTeal, width: 2),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.softTeal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isEditing ? Icons.edit : Icons.person_add,
              color: AppColors.deepTeal,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isEditing ? 'Edit Contractor' : 'Add Contractor',
            style: GoogleFonts.rubik(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name*',
                prefixIcon: const Icon(Icons.person),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: InputDecoration(
                labelText: 'Role*',
                prefixIcon: const Icon(Icons.work),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: Contractor.commonRoles
                  .map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role, style: GoogleFonts.rubik()),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedRole = value!);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Phone',
                prefixIcon: const Icon(Icons.phone),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: companyController,
              decoration: InputDecoration(
                labelText: 'Company',
                prefixIcon: const Icon(Icons.business),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hourlyRateController,
              decoration: InputDecoration(
                labelText: 'Hourly Rate (\$)',
                prefixIcon: const Icon(Icons.attach_money),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: 'Notes',
                prefixIcon: const Icon(Icons.notes),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: GoogleFonts.rubik()),
        ),
        ElevatedButton(
          onPressed: () {
            if (nameController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Name is required!'),
                  backgroundColor: AppColors.coralRed,
                ),
              );
              return;
            }

            final hourlyRate = hourlyRateController.text.isNotEmpty
                ? double.tryParse(hourlyRateController.text)
                : null;

            final contractor = Contractor(
              id: widget.contractor?.id ?? DateTime.now().toString(),
              name: nameController.text,
              role: selectedRole,
              phone:
                  phoneController.text.isNotEmpty ? phoneController.text : null,
              email:
                  emailController.text.isNotEmpty ? emailController.text : null,
              company: companyController.text.isNotEmpty
                  ? companyController.text
                  : null,
              hourlyRate: hourlyRate,
              notes:
                  notesController.text.isNotEmpty ? notesController.text : null,
              assignedProjectIds: widget.contractor?.assignedProjectIds ?? [],
            );

            if (isEditing) {
              widget.ref
                  .read(contractorsProvider.notifier)
                  .updateContractor(contractor);
            } else {
              widget.ref
                  .read(contractorsProvider.notifier)
                  .addContractor(contractor);
            }

            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isEditing ? 'Contractor updated!' : 'Contractor added!',
                ),
                backgroundColor: AppColors.softTeal,
              ),
            );
          },
          child: Text(isEditing ? 'Update' : 'Add', style: GoogleFonts.rubik()),
        ),
      ],
    );
  }
}

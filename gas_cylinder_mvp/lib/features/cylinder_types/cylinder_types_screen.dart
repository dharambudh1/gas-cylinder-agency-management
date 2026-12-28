import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class CylinderTypesScreen extends StatelessWidget {
  const CylinderTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Cylinder Types')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTypeForm(context, cubit),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Type'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: data.cylinderTypes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final c = data.cylinderTypes[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.propane_tank_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: Text(
                c.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${c.referenceId} • ${c.sizeKg} KG'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit Type',
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: () =>
                        _showTypeForm(context, cubit, existing: c),
                  ),
                  IconButton(
                    tooltip: 'Delete Type',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                    ),
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Delete Cylinder Type?',
                        message: 'Delete ${c.name} (${c.referenceId})?',
                        confirmLabel: 'Delete',
                        isDestructive: true,
                      );
                      if (!ok) return;
                      try {
                        await cubit.repo.deleteCylinderType(c.id);
                        cubit.refresh();
                      } on AppException catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.message),
                              backgroundColor: AppColors.danger,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showTypeForm(
    BuildContext context,
    AgencyCubit cubit, {
    CylinderType? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final sizeCtrl = TextEditingController(
      text: existing != null ? existing.sizeKg.toString() : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    bool isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            existing == null ? 'Add Cylinder Type' : 'Edit Cylinder Type',
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Label *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: sizeCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Size (KG) *'),
                  ),
                  const SizedBox(height: 12),
                  AppNotesField(controller: notesCtrl),
                  if (existing != null) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Active'),
                      value: isActive,
                      onChanged: (v) => setState(() => isActive = v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final size = double.tryParse(sizeCtrl.text.trim()) ?? 0;
                try {
                  await cubit.repo.saveCylinderType(
                    id: existing?.id,
                    name: nameCtrl.text,
                    sizeKg: size,
                    defaultSalePaise: existing?.defaultSalePaise ?? 0,
                    defaultRefillPaise: existing?.defaultRefillPaise ?? 0,
                    defaultPurchasePaise: existing?.defaultPurchasePaise ?? 0,
                    isActive: isActive,
                    notes: notesCtrl.text,
                  );
                  cubit.refresh();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } on AppException catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(e.message)),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

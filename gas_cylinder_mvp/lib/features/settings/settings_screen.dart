import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _footerCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<AgencyCubit>().data.settings;
    _nameCtrl = TextEditingController(text: s.agencyName);
    _addrCtrl = TextEditingController(text: s.address);
    _phoneCtrl = TextEditingController(text: s.phone);
    _footerCtrl = TextEditingController(text: s.billFooter);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _phoneCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AgencyCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Demo Data')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Agency Profile',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Agency Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _addrCtrl,
                        decoration: const InputDecoration(labelText: 'Address'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _phoneCtrl,
                        decoration: const InputDecoration(labelText: 'Phone'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _footerCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Bill Footer Text',
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () async {
                          final next = cubit.data.settings.copyWith(
                            agencyName: _nameCtrl.text.trim(),
                            address: _addrCtrl.text.trim(),
                            phone: _phoneCtrl.text.trim(),
                            billFooter: _footerCtrl.text.trim(),
                          );
                          await cubit.repo.updateSettings(next);
                          cubit.refresh();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Settings saved.')),
                            );
                          }
                        },
                        child: const Text('Save Profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo Storage Control',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Restore all parties, suppliers, stock movements, requests, and sample payments back to the initial demo state.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger),
                        ),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Reset Demo Data?',
                            message:
                                'All changes stored in this browser will be replaced with the original sample data.',
                            confirmLabel: 'Reset Data',
                            isDestructive: true,
                          );
                          if (!ok) return;
                          await cubit.repo.resetDemoData();
                          cubit.refresh();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Demo data restored.'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Reset Demo Data'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

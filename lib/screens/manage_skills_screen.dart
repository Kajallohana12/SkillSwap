import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/skill_provider.dart';
import '../models/skill.dart';

class ManageSkillsScreen extends StatefulWidget {
  const ManageSkillsScreen({super.key});

  @override
  State<ManageSkillsScreen> createState() => _ManageSkillsScreenState();
}

class _ManageSkillsScreenState extends State<ManageSkillsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SkillProvider>().loadMySkills();
    });
  }

  void _showSkillForm({Skill? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final descCtrl =
        TextEditingController(text: existing?.description ?? '');
    final expCtrl =
        TextEditingController(text: existing?.experience ?? '');
    final exchCtrl =
        TextEditingController(text: existing?.exchange ?? '');

    showDialog(
      context: context,
      builder: (ctx) {
        final provider = ctx.read<SkillProvider>();
        bool saving = false;

        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Text(existing == null ? 'Add New Skill' : 'Edit Skill'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(nameCtrl, 'Skill Name', Icons.star),
                    const SizedBox(height: 10),
                    _field(descCtrl, 'Description', Icons.description,
                        maxLines: 3),
                    const SizedBox(height: 10),
                    _field(expCtrl, 'Experience (e.g. 2 Years)',
                        Icons.work),
                    const SizedBox(height: 10),
                    _field(exchCtrl, 'Want in Exchange', Icons.swap_horiz),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white),
                  onPressed: saving
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Skill name is required')),
                            );
                            return;
                          }
                          setStateDialog(() => saving = true);

                          bool success;
                          if (existing == null) {
                            success = await provider.createSkill(
                              name: nameCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              experience: expCtrl.text.trim(),
                              exchange: exchCtrl.text.trim(),
                            );
                          } else {
                            success = await provider.updateSkill(
                              id: existing.id!,
                              name: nameCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              experience: expCtrl.text.trim(),
                              exchange: exchCtrl.text.trim(),
                            );
                          }

                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);

                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(success
                                ? existing == null
                                    ? 'Skill added!'
                                    : 'Skill updated!'
                                : provider.error ?? 'Error'),
                            backgroundColor:
                                success ? Colors.green : Colors.red,
                          ));
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(existing == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _deleteSkill(int id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Skill'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<SkillProvider>();
      final success = await provider.deleteSkill(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Skill deleted' : provider.error ?? 'Error'),
          backgroundColor: success ? Colors.green : Colors.red,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Manage My Skills'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSkillForm(),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Skill'),
      ),
      body: Consumer<SkillProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.purple));
          }

          if (provider.mySkills.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_circle_outline,
                      size: 72, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('You have no skills yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 8),
                  const Text('Tap + to add your first skill',
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Skill'),
                    onPressed: () => _showSkillForm(),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: Colors.purple,
            onRefresh: () => provider.loadMySkills(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.mySkills.length,
              itemBuilder: (context, index) {
                final skill = provider.mySkills[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6)
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: Colors.purple.shade100,
                      child: Text(
                        skill.name.isNotEmpty
                            ? skill.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.purple,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(skill.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (skill.experience.isNotEmpty)
                          Text('Experience: ${skill.experience}',
                              style: const TextStyle(fontSize: 12)),
                        if (skill.exchange.isNotEmpty)
                          Text('Wants: ${skill.exchange}',
                              style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showSkillForm(existing: skill),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _deleteSkill(skill.id!, skill.name),
                          tooltip: 'Delete',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

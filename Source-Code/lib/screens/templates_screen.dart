import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/packsmart_provider.dart';
import 'create_trip_screen.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final templates = provider.allTemplates;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: templates.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final t = templates[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: t.isCustom
                    ? scheme.tertiaryContainer
                    : scheme.secondaryContainer,
                child: Icon(t.type.icon),
              ),
              title: Text(
                t.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${t.description}\n${t.items.length} items • ${t.climate.label}',
                ),
              ),
              isThreeLine: true,
              trailing: t.isCustom
                  ? IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => provider.deleteCustomTemplate(t.id),
                    )
                  : const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CreateTripScreen(initialTemplate: t),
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

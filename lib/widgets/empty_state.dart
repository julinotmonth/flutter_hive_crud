import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(color: cs.primaryContainer.withOpacity(0.3), shape: BoxShape.circle),
              child: Icon(Icons.task_alt_rounded, size: 60, color: cs.primary.withOpacity(0.5)),
            ),
            const SizedBox(height: 24),
            Text('No Tasks Yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cs.onSurface)),
            const SizedBox(height: 8),
            Text('Tap the + button to create your first task\nand start being productive!', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: cs.onSurface.withOpacity(0.5), height: 1.5)),
          ],
        ),
      ),
    );
  }
}

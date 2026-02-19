import 'package:flutter/material.dart';

class StyleManagerPage extends StatelessWidget {
  const StyleManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Style Manager (Business)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Brand Styles',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildStyleCard(
            context,
            'Minimalist White',
            'Clean, bright lighting with white background.',
            isActive: true,
          ),
          _buildStyleCard(
            context,
            'Rustic Wood',
            'Warm tones, wooden textures, cozy atmosphere.',
          ),
          _buildStyleCard(
            context,
            'Cyberpunk Neon',
            'High contrast, blue and pink neon lights.',
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Upload feature coming soon!')),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Create New Style (Upload Images)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleCard(BuildContext context, String title, String description, {bool isActive = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isActive ? const BorderSide(color: Colors.blue, width: 2) : BorderSide.none,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? Colors.blue : Colors.grey[300],
          child: Icon(Icons.style, color: isActive ? Colors.white : Colors.grey[600]),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: isActive
            ? const Icon(Icons.check_circle, color: Colors.blue)
            : OutlinedButton(
                onPressed: () {
                  // TODO: Set active style logic
                },
                child: const Text('Activate'),
              ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import '../providers/copy_provider.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CopyProvider>(context);
    final result = provider.result;
    final image = provider.currentImage;

    if (result == null || image == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: const Center(child: Text('No result available.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generated Copy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: result.content));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Display
            SizedBox(
              height: 300,
              child: provider.enhancedImage != null
                ? Image.memory(
                    provider.enhancedImage!,
                    fit: BoxFit.cover,
                  )
                : (kIsWeb 
                  ? Image.network(
                      image.path, 
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                    )),
            ),

            // Enhance Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: ElevatedButton.icon(
                onPressed: provider.isEnhancing 
                    ? null 
                    : () async {
                        await provider.enhanceImage();
                      },
                icon: provider.isEnhancing 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                    : const Icon(Icons.auto_fix_high),
                label: Text(provider.isEnhancing ? "Enhancing..." : "Magic Enhance (Flux.1)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mode: ${result.mode.toUpperCase()}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      MarkdownBody(data: result.content),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: result.tags.map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Colors.blue[50],
                        )).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Metadata/Debug Info
            if (result.metadata.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ExpansionTile(
                  title: const Text('Debug Info', style: TextStyle(fontSize: 12)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        result.metadata.toString(),
                        style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context);
        },
        label: const Text('Try Another'),
        icon: const Icon(Icons.camera_alt),
      ),
    );
  }
}

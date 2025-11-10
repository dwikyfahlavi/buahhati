import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddContentForm extends StatefulWidget {
  const AddContentForm({super.key});

  @override
  _AddContentFormState createState() => _AddContentFormState();
}

class _AddContentFormState extends State<AddContentForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  String _selectedType = 'image'; // Default value for the dropdown

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _addContentItem() async {
    if (_formKey.currentState!.validate()) {
      String title = _titleController.text.trim();
      String type = _selectedType; // Get the selected type
      String url = _urlController.text.trim();

      try {
        await FirebaseFirestore.instance.collection('content_items').add({
          'title': title,
          'type': type,
          'url': url,
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Konten berhasil ditambahkan')),
        );
        _formKey.currentState!.reset();
        setState(() {
          _selectedType = 'image'; // Reset dropdown to default
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan konten : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Konten'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mohon masukkan judul';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Tipe'),
                items: ['image', 'video']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(labelText: 'URL'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mohon masukkan URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addContentItem,
                child: const Text('Tambah Konten'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

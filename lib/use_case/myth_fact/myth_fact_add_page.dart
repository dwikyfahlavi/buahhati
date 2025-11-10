import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMythFactForm extends StatefulWidget {
  const AddMythFactForm({super.key});

  @override
  _AddMythFactFormState createState() => _AddMythFactFormState();
}

class _AddMythFactFormState extends State<AddMythFactForm> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _addMythFactItem() async {
    if (_formKey.currentState!.validate()) {
      String question = _questionController.text.trim();
      String answer = _answerController.text.trim();

      try {
        await FirebaseFirestore.instance.collection('myth_fact').add({
          'question': question,
          'answer': answer,
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mitos/Fakta berhasil ditambahkan')),
        );
        _formKey.currentState!.reset();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan mitos/fakta : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Mitos/Fakta'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Pertanyaan'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Silakan masukkan pertanyaan';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _answerController,
                decoration: const InputDecoration(labelText: 'Jawaban'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Silakan masukkan jawaban';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addMythFactItem,
                child: const Text('Tambahkan Mitos/Fakta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

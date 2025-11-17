import 'package:flutter/material.dart';
import '../models/tenis.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class AddTenisScreen extends StatefulWidget {
  const AddTenisScreen({super.key});

  @override
  State<AddTenisScreen> createState() => _AddTenisScreenState();
}

class _AddTenisScreenState extends State<AddTenisScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _marcaController = TextEditingController();
  final _valorCompraController = TextEditingController();
  final _valorAtualController = TextEditingController();
  final _imagemController = TextEditingController();
  Condicao _selectedCondicao = Condicao.novo;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nomeController.dispose();
    _marcaController.dispose();
    _valorCompraController.dispose();
    _valorAtualController.dispose();
    _imagemController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // Copy image to app directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = path.basename(image.path);
      final String localPath = path.join(appDir.path, fileName);
      final File localImage = await File(image.path).copy(localPath);

      setState(() {
        _selectedImage = localImage;
        _imagemController.text = localPath; // Store local path
      });
    }
  }

  void _saveTenis() {
    if (_formKey.currentState!.validate()) {
      final tenis = Tenis(
        id: DateTime.now().millisecondsSinceEpoch, // Simple ID generation
        nome: _nomeController.text,
        marca: _marcaController.text,
        valorCompra: double.parse(_valorCompraController.text),
        valorAtual: double.parse(_valorAtualController.text),
        condicao: _selectedCondicao,
        imagem: _imagemController.text.isEmpty
            ? 'https://example.com/default.jpg'
            : _imagemController.text,
      );

      Navigator.of(context).pop(tenis); // Return the new tenis
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Tênis'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Tênis',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _marcaController,
                decoration: const InputDecoration(
                  labelText: 'Marca',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _valorCompraController,
                decoration: const InputDecoration(
                  labelText: 'Valor de Compra (R\$)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Campo obrigatório';
                  if (double.tryParse(value) == null) return 'Digite um valor válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _valorAtualController,
                decoration: const InputDecoration(
                  labelText: 'Valor Atual (R\$)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Campo obrigatório';
                  if (double.tryParse(value) == null) return 'Digite um valor válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Condicao>(
                value: _selectedCondicao,
                decoration: const InputDecoration(
                  labelText: 'Condição',
                  border: OutlineInputBorder(),
                ),
                items: Condicao.values.map((condicao) {
                  return DropdownMenuItem(
                    value: condicao,
                    child: Text(condicao.displayName),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedCondicao = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _imagemController,
                      decoration: const InputDecoration(
                        labelText: 'Imagem',
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text('Selecionar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
              if (_selectedImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Image.file(
                    _selectedImage!,
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTenis,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.yellow,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Salvar Tênis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

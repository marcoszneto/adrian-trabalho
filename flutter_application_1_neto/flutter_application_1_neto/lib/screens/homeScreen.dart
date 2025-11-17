import 'package:flutter/material.dart';
import '../models/tenis.dart';
import '../widgets/app_header.dart';
import 'addTenisScreen.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Tenis> tenises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    setState(() => _isLoading = true);
    // Simulação de carregamento
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        // Dados de Tênis
        tenises = [
          Tenis(
            id: 1,
            nome: 'Air Jordan 1',
            marca: 'Nike',
            valorCompra: 200.0,
            valorAtual: 250.0,
            condicao: Condicao.novo,
            imagem: 'https://tse4.mm.bing.net/th/id/OIP.k007CEnE5Hu-5_VE8YAjyQHaFS?w=2600&h=1857&rs=1&pid=ImgDetMain&o=7&rm=3',
          ),
          Tenis(
            id: 2,
            nome: 'Yeezy Boost 350',
            marca: 'Adidas',
            valorCompra: 300.0,
            valorAtual: 400.0,
            condicao: Condicao.usado,
            imagem: 'https://stockx.imgix.net/images/Adidas-Yeezy-Boost-350-V2-Zebra-Product-1.jpg?fit=fill&bg=FFFFFF&w=700&h=500&auto=format,compress&q=90&dpr=2&trim=color&updated_at=1606321670',
          ),
          Tenis(
            id: 3,
            nome: 'Converse Chuck Taylor',
            marca: 'Converse',
            valorCompra: 50.0,
            valorAtual: 60.0,
            condicao: Condicao.novo,
            imagem: 'https://tse3.mm.bing.net/th/id/OIP.dGHdWwjkKLhupFZYgS6R-QHaFP?rs=1&pid=ImgDetMain&o=7&rm=3',
          ),
        ];
        _isLoading = false;
      });
    });
  }

  void _addTenis() async {
    final result = await Navigator.push<Tenis>(
      context,
      MaterialPageRoute(builder: (context) => const AddTenisScreen()),
    );

    if (result != null) {
      setState(() {
        tenises.add(result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${result.nome} foi adicionado!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : tenises.isEmpty
              ? const Center(child: Text('Nenhum tênis adicionado ainda.'))
              : ListView.builder(
                  itemCount: tenises.length,
                  itemBuilder: (context, index) {
                    final tenis = tenises[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: _buildTenisTile(tenis),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTenis,
        backgroundColor: Colors.yellow,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Widget para construir o tile de um tênis
  Widget _buildTenisTile(Tenis tenis) {
    return ListTile(
      leading: tenis.imagem.startsWith('http')
          ? Image.network(
              tenis.imagem,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
            )
          : Image.asset(
              tenis.imagem,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
            ),
      title: Text(tenis.nome),
      subtitle: Text(tenis.condicao.displayName),
      onTap: () => _showTenisDetails(tenis),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') {
            // TODO: Implementar edição
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Editar ${tenis.nome} - Em breve!')),
            );
          } else if (value == 'delete') {
            setState(() {
              tenises.removeWhere((t) => t.id == tenis.id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${tenis.nome} foi removido.')),
            );
          }
        },
        itemBuilder: (BuildContext context) => [
          const PopupMenuItem<String>(
            value: 'edit',
            child: Text('Editar'),
          ),
          const PopupMenuItem<String>(
            value: 'delete',
            child: Text('Deletar'),
          ),
        ],
      ),
    );
  }

  void _showTenisDetails(Tenis tenis) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(tenis.nome),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                constraints: const BoxConstraints(maxHeight: 250, maxWidth: 300),
                child: tenis.imagem.startsWith('http')
                    ? Image.network(
                        tenis.imagem,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 100),
                      )
                    : Image.asset(
                        tenis.imagem,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 100),
                      ),
              ),
              const SizedBox(height: 16),
              Text('Marca: ${tenis.marca}'),
              Text('Condição: ${tenis.condicao.displayName}'),
              const SizedBox(height: 8),
              Text(
                'Valor de Compra: R\$ ${tenis.valorCompra.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Valor Atual: R\$ ${tenis.valorAtual.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }
}

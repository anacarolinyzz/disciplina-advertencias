
import 'package:flutter/material.dart';
import '../services/dados_service.dart';

class DrawerTest extends StatelessWidget {
  const DrawerTest({super.key});

  void _voltarInicio(BuildContext context) {
    Navigator.pop(context);
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
    );
  }

  Future<void> _sair(BuildContext context) async {
    await DadosService.instancia.encerrarSessao();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 49, 49, 49),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Início'),
            onTap: () => _voltarInicio(context),
          ),

          ListTile(
            leading: const Icon(Icons.person_search),
            title: const Text('Alunos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/alunos');
            },
          ),

          ListTile(
            leading: const Icon(Icons.edit_note),
            title: const Text('Advertência'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/advertencia');
            },
          ),

          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Relatórios'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/relatorios');
            },
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Usuário'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/usuario');
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuração'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/configuracao');
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Sair',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _sair(context),
          ),
        ],
      ),
    );
  }
}

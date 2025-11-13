// lib/main.dart
import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'password.dart';

void main() {
  runApp(const PasswordApp());
}

class PasswordApp extends StatelessWidget {
  const PasswordApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Password Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PasswordHomePage(),
    );
  }
}

class PasswordHomePage extends StatefulWidget {
  const PasswordHomePage({super.key});
  @override
  State<PasswordHomePage> createState() => _PasswordHomePageState();
}

class _PasswordHomePageState extends State<PasswordHomePage> {
  final DBHelper db = DBHelper();
  List<PasswordEntry> items = [];

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  Future<void> _refreshList() async {
    final list = await db.getAllPasswords();
    setState(() => items = list);
  }

  void _showForm({PasswordEntry? item}) {
    final titleCtr = TextEditingController(text: item?.title ?? '');
    final userCtr = TextEditingController(text: item?.username ?? '');
    final passCtr = TextEditingController(text: item?.password ?? '');
    //final noteCtr = TextEditingController(text: item?.note ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'Tambah Password' : 'Edit Password'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: titleCtr, decoration: const InputDecoration(labelText: 'Judul')),
              TextField(controller: userCtr, decoration: const InputDecoration(labelText: 'Username')),
              TextField(controller: passCtr, decoration: const InputDecoration(labelText: 'Password')),
              //TextField(controller: noteCtr, decoration: const InputDecoration(labelText: 'Catatan')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final newItem = PasswordEntry(
                id: item?.id,
                title: titleCtr.text,
                username: userCtr.text,
                password: passCtr.text,
                //note: noteCtr.text,
              );
              if (item == null) {
                await db.insertPassword(newItem);
              } else {
                await db.updatePassword(newItem);
              }
              Navigator.pop(context);
              _refreshList();
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus?'),
        content: const Text('Anda yakin ingin menghapus data ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await db.deletePassword(id);
              Navigator.pop(context);
              _refreshList();
            },
            child: const Text('Hapus'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas CRUD SQFLite'),
      ),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada data. Tekan + untuk tambah.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final p = items[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(p.title),
                    subtitle: Text('User: ${p.username}'),//\nNote: ${p.note}'),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.lightBlue),
                          onPressed: () => _showForm(item: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(p.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

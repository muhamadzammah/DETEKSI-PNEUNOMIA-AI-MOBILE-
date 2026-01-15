import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _loading = true);
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final response = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    setState(() {
      _tasks = List<Map<String, dynamic>>.from(response);
      _loading = false;
    });
  }

  Future<void> _addTask() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Tugas Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = supabase.auth.currentUser;
              if (user == null) return;

              await supabase.from('tasks').insert({
                'user_id': user.id,
                'title': titleController.text.trim(),
                'description': descController.text.trim(),
                'is_done': false,
              });

              if (mounted) Navigator.pop(context);
              _loadTasks();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleTaskDone(String id, bool isDone) async {
    await supabase.from('tasks').update({'is_done': !isDone}).eq('id', id);
    _loadTasks();
  }

  Future<void> _deleteTask(String id) async {
    await supabase.from('tasks').delete().eq('id', id);
    _loadTasks();
  }

  Future<void> _editTask(Map<String, dynamic> task) async {
    final titleController = TextEditingController(text: task['title']);
    final descController = TextEditingController(text: task['description']);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Tugas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await supabase
                  .from('tasks')
                  .update({
                    'title': titleController.text.trim(),
                    'description': descController.text.trim(),
                  })
                  .eq('id', task['id']);
              if (mounted) Navigator.pop(context);
              _loadTasks();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo[50],
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: _addTask)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? const Center(
              child: Text(
                'Belum ada tugas 📋',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                final isDone = task['is_done'] as bool;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: IconButton(
                      icon: Icon(
                        isDone
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isDone ? Colors.green : Colors.grey,
                      ),
                      onPressed: () => _toggleTaskDone(task['id'], isDone),
                    ),
                    title: Text(
                      task['title'],
                      style: TextStyle(
                        fontSize: 16,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: isDone ? Colors.grey : Colors.black,
                      ),
                    ),
                    subtitle: Text(
                      task['description'] ?? '',
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: PopupMenuButton(
                      icon: const Icon(Icons.more_vert),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: const Text('Edit'),
                          onTap: () => Future.delayed(
                            const Duration(milliseconds: 200),
                            () => _editTask(task),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: const Text('Hapus'),
                          onTap: () => Future.delayed(
                            const Duration(milliseconds: 200),
                            () => _deleteTask(task['id']),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

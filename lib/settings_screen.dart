import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  User? user = FirebaseAuth.instance.currentUser;

  Future<QuerySnapshot<Map<String, dynamic>>>? usersFuture;

  @override
  void initState() {
    super.initState();

    if (user != null) {
      usersFuture = loadUsers();
    }
  }

  // Получение пользователей из Firebase
  Future<QuerySnapshot<Map<String, dynamic>>> loadUsers() {
    return FirebaseFirestore.instance.collection('users').get();
  }

  // Авторизация через Google
  Future<void> login() async {
    try {
      final result = await FirebaseAuth.instance.signInWithPopup(
        GoogleAuthProvider(),
      );

      if (!mounted) return;

      setState(() {
        user = result.user;
        usersFuture = loadUsers();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка входа: $e')));
    }
  }

  // Выход из аккаунта
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    setState(() {
      user = null;
      usersFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),

      body: Center(
        child: Column(
          children: [
            if (user == null)
              ElevatedButton(
                onPressed: login,
                child: const Text('Войти через Google'),
              )
            else ...[
              Text('Вы вошли как: ${user!.displayName ?? user!.email}'),

              ElevatedButton(onPressed: logout, child: const Text('Выйти')),

              const Text(
                'Пользователи Firebase',
                style: TextStyle(fontSize: 24),
              ),

              // Асинхронная загрузка пользователей
              Expanded(
                child: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  future: usersFuture,

                  builder: (context, snapshot) {
                    // Ожидание
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Ошибка
                    if (snapshot.hasError) {
                      return Text('Ошибка: ${snapshot.error}');
                    }

                    // Отсутствие данных
                    if (!snapshot.hasData) {
                      return const Text('Нет данных');
                    }

                    final users = snapshot.data!.docs;

                    // Отображение пользователей
                    return ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(
                            users[index].data()['username'] ?? 'Без имени',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

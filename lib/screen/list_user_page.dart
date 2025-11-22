// File: lib/screen/ListUserPage.dart

import 'package:flutter/material.dart';
import 'package:ecommerce/model/ModelUser.dart';
import 'package:ecommerce/services/userservices.dart'; // Pastikan path ini benar (UserServices)
import 'package:ecommerce/screen/add_user_page.dart'; // Import halaman AddUserPage

// Konstanta Gaya
const Color primaryColor = Color(0xFF5D4037); // Coklat Gelap
const Color accentColor = Color(0xFFFDD835); // Kuning Emas

class ListUserPage extends StatefulWidget {
  const ListUserPage({super.key});

  @override
  State<ListUserPage> createState() => _ListUserPageState();
}

class _ListUserPageState extends State<ListUserPage> {
  late Future<List<ModelUser>> futureUsers;
  final UserService userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // --- FUNGSI LOAD & REFRESH DATA ---
  void _loadUsers() {
    // Memuat ulang daftar pengguna, menggunakan setState agar FutureBuilder me-render ulang
    setState(() {
      futureUsers = userService.getUsers(); 
      // Catatan: Asumsi getUsers() sudah melakukan mapping List<dynamic> ke List<ModelUser>
    });
  }

  // --- FUNGSI NAVIGASI & REFRESH (Tambah User) ---
  void _navigateToAddUser() {
    // Navigasi ke AddUserPage. Menunggu hasil (result) dari halaman tersebut.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddUserPage()),
    ).then((result) {
      // Jika hasil adalah true (menandakan user berhasil ditambahkan), muat ulang daftar
      if (result == true) {
        _loadUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Daftar pengguna diperbarui!'),
            backgroundColor: Colors.blueGrey,
            duration: Duration(seconds: 1),
          ),
        );
      }
    });
  }

  // --- FUNGSI DETAIL USER (Menampilkan Dialog) ---
  void _showUserDetail(ModelUser user) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Detail Pengguna', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('ID: ${user.id}'),
                Text('Nama: ${user.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Email: ${user.email}'),
                Text('Role: ${user.role ?? '-'}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Tutup', style: TextStyle(color: primaryColor)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        elevation: 8,
      ),
      body: FutureBuilder<List<ModelUser>>(
        future: futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Gagal memuat data pengguna: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 60, color: primaryColor.withOpacity(0.6)),
                  const SizedBox(height: 10),
                  const Text('Tidak ada pengguna ditemukan', style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }

          final users = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return _UserListItem(
                user: user,
                // Panggil fungsi _showUserDetail saat item diklik
                onTap: () => _showUserDetail(user),
              );
            },
          );
        },
      ),
      
      // --- FLOATING ACTION BUTTON UNTUK TAMBAH USER ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddUser, 
        icon: const Icon(Icons.person_add, color: primaryColor),
        label: const Text('Tambah User', style: TextStyle(color: primaryColor)),
        backgroundColor: accentColor,
      ),
    );
  }
}

// =========================================================
//             WIDGET ITEM PENGGUNA (MODIFIKASI)
// =========================================================

class _UserListItem extends StatelessWidget {
  final ModelUser user;
  // Tambahkan VoidCallback untuk menangani onTap
  final VoidCallback onTap; 

  const _UserListItem({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accentColor,
          child: Text(
            user.id.toString(), // Tampilkan ID
            style: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text('Role: ${user.role ?? '-'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        trailing: const Icon(Icons.info_outline, size: 18, color: primaryColor),
        onTap: onTap, // Gunakan VoidCallback yang diterima
      ),
    );
  }
}
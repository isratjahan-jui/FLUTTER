import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AdminService.dart';

class UserManagementController extends StatefulWidget {
  const UserManagementController({super.key});

  @override
  State<UserManagementController> createState() => _UserManagementControllerState();
}

class _UserManagementControllerState extends State<UserManagementController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminService>().fetchAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminService = context.watch<AdminService>();

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: adminService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: adminService.allUsers.length,
              itemBuilder: (context, index) {
                final user = adminService.allUsers[index];
                return ListTile(
                  leading: CircleAvatar(child: Text(user.name[0])),
                  title: Text(user.name),
                  subtitle: Text('${user.role.name} • ${user.email}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      // Show user details or block option
                    },
                  ),
                );
              },
            ),
    );
  }
}

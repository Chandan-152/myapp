import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    var box = await Hive.openBox('users');
    List<Map<String, dynamic>> loadedUsers = [];
    for (var key in box.keys) {
      var user = box.get(key);
      Map<String, dynamic> userData = Map<String, dynamic>.from(user);
      // Add loan status if not present
      userData.putIfAbsent('loanStatus', () => 'Pending');
      loadedUsers.add(userData);
    }
    setState(() {
      users = loadedUsers;
    });
  }

  void _updateLoanStatus(int index, String status) async {
    var box = await Hive.openBox('users');
    var email = users[index]['email'];
    var user = Map<String, dynamic>.from(box.get(email));
    user['loanStatus'] = status;
    await box.put(email, user);

    setState(() {
      users[index]['loanStatus'] = status;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Loan marked as $status")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TVS Credit Limited - Admin"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: users.isEmpty
            ? const Center(
                child: Text(
                  "No registered users yet",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              )
            : ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  var user = users[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ExpansionTile(
                      title: Text(
                        user['name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Text("Loan Status: ${user['loanStatus']}"),
                      children: [
                        ListTile(
                          title: Text("Email: ${user['email']}"),
                        ),
                        ListTile(
                          title: Text("Mobile: ${user['mobile']}"),
                        ),
                        ListTile(
                          title: Text("Location: ${user['location']}"),
                        ),
                        ListTile(
                          title: Text("Documents Uploaded:"),
                          subtitle: Text(
                              "Aadhar: ${user['aadhar'] ?? 'No'}\nPAN: ${user['pan'] ?? 'No'}\nPassbook: ${user['passbook'] ?? 'No'}\nPassport Photo: ${user['passport'] ?? 'No'}"),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green),
                                onPressed: () =>
                                    _updateLoanStatus(index, 'Processed'),
                                child: const Text("Processed")),
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                onPressed: () =>
                                    _updateLoanStatus(index, 'Canceled'),
                                child: const Text("Cancel")),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

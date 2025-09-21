import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';

class UserPage extends StatefulWidget {
  final String userEmail;
  const UserPage({super.key, required this.userEmail});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  int _selectedTab = 0;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController tenureController = TextEditingController();

  // Image paths for documents
  File? aadharFile;
  File? panFile;
  File? passbookFile;
  File? passportFile;

  // Loan status list
  List<Map<String, dynamic>> loans = [];

  // EMI Calculation
  double calculateEMI(double principal, double annualRate, int months) {
    double monthlyRate = annualRate / 12 / 100;
    return principal * monthlyRate * pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
  }

  Future<void> pickImage(String type) async {
    final picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        switch (type) {
          case 'aadhar':
            aadharFile = File(pickedFile.path);
            break;
          case 'pan':
            panFile = File(pickedFile.path);
            break;
          case 'passbook':
            passbookFile = File(pickedFile.path);
            break;
          case 'passport':
            passportFile = File(pickedFile.path);
            break;
        }
      });
    }
  }

  void processLoan(String type) {
    if (amountController.text.isEmpty || tenureController.text.isEmpty) return;

    double amount = double.parse(amountController.text);
    int tenure = int.parse(tenureController.text);
    double interestRate;

    if (type == 'Personal') interestRate = 12;
    else if (type == 'Home') interestRate = 7;
    else interestRate = 9; // Vehicle

    double emi = calculateEMI(amount, interestRate, tenure);

    loans.add({
      'type': type,
      'amount': amount,
      'tenure': tenure,
      'emi': emi.toStringAsFixed(2),
      'status': 'Pending',
      'remark': '',
      'documents': {
        'Aadhar': aadharFile?.path,
        'PAN': panFile?.path,
        'Passbook': passbookFile?.path,
        'Passport': passportFile?.path,
      }
    });

    // Reset
    amountController.clear();
    tenureController.clear();
    aadharFile = panFile = passbookFile = passportFile = null;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<String> tabs = ['Personal', 'Home', 'Vehicle'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('TVS Credit Limited'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.userEmail),
              accountEmail: Text(widget.userEmail),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Tabs
          Container(
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(tabs.length, (index) {
                return TextButton(
                  onPressed: () => setState(() => _selectedTab = index),
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: _selectedTab == index ? Colors.blue : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Loan input
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('${tabs[_selectedTab]} Loan',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          TextField(
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Amount'),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: tenureController,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Tenure (months)'),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            children: [
                              ElevatedButton(
                                onPressed: () => pickImage('aadhar'),
                                child: Text(
                                    aadharFile == null ? 'Upload Aadhar' : 'Aadhar ✓'),
                              ),
                              ElevatedButton(
                                onPressed: () => pickImage('pan'),
                                child:
                                    Text(panFile == null ? 'Upload PAN' : 'PAN ✓'),
                              ),
                              ElevatedButton(
                                onPressed: () => pickImage('passbook'),
                                child: Text(passbookFile == null
                                    ? 'Upload Passbook'
                                    : 'Passbook ✓'),
                              ),
                              ElevatedButton(
                                onPressed: () => pickImage('passport'),
                                child: Text(passportFile == null
                                    ? 'Upload Passport'
                                    : 'Passport ✓'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                              onPressed: () => processLoan(tabs[_selectedTab]),
                              child: const Text('Process Loan')),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('My Activity',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: loans.length,
                    itemBuilder: (context, index) {
                      var loan = loans[index];
                      return Card(
                        child: ListTile(
                          title: Text('${loan['type']} Loan - ₹${loan['amount']}'),
                          subtitle: Text('Status: ${loan['status']}'),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text('${loan['type']} Loan Detail'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('EMI: ₹${loan['emi']}'),
                                    Text('Tenure: ${loan['tenure']} months'),
                                    Text('Status: ${loan['status']}'),
                                    Text('Remark: ${loan['remark']}'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close')),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

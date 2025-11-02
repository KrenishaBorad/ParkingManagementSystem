import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:parkinmanagementsystem/about_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ManageWatchmenPage.dart';
import 'Setting_drawer.dart';
import 'package:parkinmanagementsystem/history_page.dart';
import 'package:parkinmanagementsystem/loginpage.dart';
import 'admin_notes_page.dart';
import 'help_support_page.dart';


class AdminPage extends StatefulWidget {
  final String email;
  AdminPage({required this.email});

  @override
  _AdminPageState createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int totalSlots = 50;
  int reservedSlots = 0;
  int availableSlots = 0;
  String email = ''; // Variable to hold the email
  @override
  void initState() {
    super.initState();
    fetchReservations();
    _getEmail(); // Fetch email from SharedPreferences
  }
  Future<void> fetchReservations() async {
    try {
      QuerySnapshot querySnapshot =
      await _firestore.collection('current_reservations').get();
      setState(() {
        reservedSlots = querySnapshot.docs.length;
        availableSlots = totalSlots - reservedSlots;
      });
    } catch (e) {
      print("Error fetching reservations: $e");
    }
  }
  Future<List<Map<String, dynamic>>> fetchReservationsList() async {
    try {
      QuerySnapshot querySnapshot =
      await _firestore.collection('current_reservations').get();

      return querySnapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'slot': doc['slot'],
          'name': doc['name'],
          'mobile': doc['mobile'],
          'vehicle': doc['vehicle'],
          'entryTime': doc['entryTime'],
        };
      }).toList();
    } catch (e) {
      print("Error fetching reservation list: $e");
      return [];
    }
  }

  Future<void> _getEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      email = prefs.getString('email') ?? ''; // Fetch email from SharedPreferences
    });
  }

  Future<void> _removeParkingSlot(String docId, Map<String, dynamic> data) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm Deletion"),
        content: Text("Are you sure you want to delete this reservation?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        DocumentReference slotRef = _firestore.collection('current_reservations').doc(docId);

        await _firestore.collection('past_reservations').add({
          'slot': data['slot'],
          'name': data['name'],
          'mobile': data['mobile'],
          'vehicle': data['vehicle'],
          'entryTime': data['entryTime'],
          'exitTime': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        });

        await slotRef.delete();
        fetchReservations(); // Refresh slot count
      } catch (e) {
        print("Error removing parking slot: $e");
      }
    }
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    String firstLetter = email.isNotEmpty ? email[0].toUpperCase() : '';
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Penal'),
        backgroundColor: Colors.teal,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.teal.shade900, Colors.teal.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              accountEmail: Text(email),
              accountName: Text("Welcome!"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Text(
                  firstLetter,
                  style: TextStyle(fontSize: 45.0, color: Colors.teal, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.people),
              title: Text('Manage Watchmen'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ManageWatchmenPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.note),
              title: Text('Notes'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AdminNotesPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.help),
              title: Text('Help & Support'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => HelpSupportPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.info),
              title: Text('About'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AboutPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('History'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => HistoryPage()));
              },
            ),

            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text(
                    "$availableSlots",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  Text(
                    "Available",
                    style: TextStyle(fontSize: 18, color: Colors.green),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    "$reservedSlots",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  Text(
                    "Reserved",
                    style: TextStyle(fontSize: 18, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      value: reservedSlots.toDouble(),
                      color: Colors.red,
                      title: reservedSlots > 0 ? '$reservedSlots' : '',
                      radius: 60,
                      titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      value: availableSlots.toDouble(),
                      color: Colors.green,
                      title: availableSlots > 0 ? '$availableSlots' : '',
                      radius: 60,
                      titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '🚗 Current Parking List',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchReservationsList(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return Center(child: Text("No data available"));
                }
                List<Map<String, dynamic>> reservations = snapshot.data!;
                return ListView.builder(
                  itemCount: reservations.length,
                  itemBuilder: (context, index) {
                    var reservation = reservations[index];
                    return Card(
                      margin: EdgeInsets.all(10),
                      child: ListTile(
                        leading: Icon(Icons.local_parking, color: Colors.blue),
                        title: Text('${reservation['slot']} - ${reservation['name']}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mobile: ${reservation['mobile']}'),
                            Text('Vehicle: ${reservation['vehicle']}'),
                            Text('Entry: ${reservation['entryTime']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _removeParkingSlot(reservation['id'], reservation);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

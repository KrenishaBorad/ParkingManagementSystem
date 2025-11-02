import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:parkinmanagementsystem/watchman_notes_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'history_page.dart'; // Ensure you have the HistoryPage implemented
import 'loginpage.dart';
class WatchmanHomePage extends StatefulWidget {
  final String email;
  WatchmanHomePage({required this.email});
  @override
  _WatchmanHomePageState createState() => _WatchmanHomePageState();
}
class _WatchmanHomePageState extends State<WatchmanHomePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _selectedIndex = 0;
  List<int> bookedSlots = [];
  String? userEmail;
  String? userName;
  String email = '';

  @override
  void initState() {
    super.initState();
    fetchBookedSlots();
    _getUserDetails();
  }

  Future<void> _getUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userEmail = prefs.getString('email');
      userName = prefs.getString('userName');
    });
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  Future<void> fetchBookedSlots() async {
    QuerySnapshot querySnapshot =
    await _firestore.collection('current_reservations').get();
    setState(() {
      bookedSlots = querySnapshot.docs
          .map((doc) => int.parse(doc['slot'].split(" ")[1]))
          .toList();
    });
  }

  Future<List<Map<String, dynamic>>> getReservations() async {
    QuerySnapshot querySnapshot =
    await _firestore.collection('current_reservations').get();
    return querySnapshot.docs.map((doc) {
      return {
        'slot': doc['slot'],
        'name': doc['name'],
        'mobile': doc['mobile'],
        'vehicle': doc['vehicle'],
        'entryTime': doc['entryTime'],
      };
    }).toList();
  }

  Future<void> _removeParkingSlot(String slot) async {
    await _firestore.collection('current_reservations').doc(slot).delete();
    fetchBookedSlots();
  }

  Future<void> _addParkingSlot(String slot) async {
    await _firestore.collection('current_reservations').doc(slot).set({
      'slot': slot,
      'name': '',
      'mobile': '',
      'vehicle': '',
      'entryTime': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
    });
    fetchBookedSlots();
  }

  void _showBookingForm() {
    String? selectedSlot;
    TextEditingController nameController = TextEditingController();
    TextEditingController mobileController = TextEditingController();
    TextEditingController vehicleController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Book a Parking Slot',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 15),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Select Slot'),
                items: List.generate(50, (index) {
                  String slot = 'Slot ${index + 1}';
                  return bookedSlots.contains(index + 1)
                      ? null
                      : DropdownMenuItem(
                    value: slot,
                    child: Text(slot),
                  );
                }).where((item) => item != null).cast<DropdownMenuItem<String>>().toList(),
                onChanged: (value) => selectedSlot = value,
              ),
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: mobileController,
                decoration: InputDecoration(labelText: 'Mobile Number'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: vehicleController,
                decoration: InputDecoration(labelText: 'Vehicle Details'),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  if (selectedSlot != null &&
                      nameController.text.isNotEmpty &&
                      mobileController.text.isNotEmpty &&
                      vehicleController.text.isNotEmpty) {
                    await _firestore
                        .collection('current_reservations')
                        .doc(selectedSlot)
                        .set({
                      'slot': selectedSlot,
                      'name': nameController.text,
                      'mobile': mobileController.text,
                      'vehicle': vehicleController.text,
                      'entryTime': DateFormat('yyyy-MM-dd HH:mm:ss')
                          .format(DateTime.now()),
                    });
                    Navigator.pop(context);
                    fetchBookedSlots();
                  }
                },
                child: Text('Confirm Booking',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildParkingSlots() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: getReservations(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        Map<String, Map<String, dynamic>> reservationData = {};
        for (var item in snapshot.data!) {
          reservationData[item['slot']] = item;
        }

        return GridView.builder(
          padding: EdgeInsets.all(10),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.2,
          ),
          itemCount: 50,
          itemBuilder: (context, index) {
            String slot = 'Slot ${index + 1}';
            bool isReserved = reservationData.containsKey(slot);

            return GestureDetector(
              onTap: () {
                if (isReserved) {
                  var data = reservationData[slot]!;
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('Reservation Details'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Name: ${data['name']}'),
                          Text('Mobile: ${data['mobile']}'),
                          Text('Vehicle: ${data['vehicle']}'),
                          Text('Entry Time: ${data['entryTime']}'),
                        ],
                      ),
                      actions: [
                        TextButton(
                          child: Text('Close'),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  );
                }
              },
              child: Card(
                color: isReserved ? Colors.red.shade400 : Colors.teal.shade50,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 8, // Adding shadow for a lifted effect
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(slot,
                        style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text(
                      isReserved ? 'Reserved' : 'Available',
                      style: TextStyle(fontSize: 14, color: Colors.black),
                    ),
                    if (isReserved)
                      SizedBox(height: 10),
                    if (isReserved)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        ),
                        icon: Icon(Icons.delete),
                        label: Text("Remove"),
                        onPressed: () => _removeParkingSlot(slot),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String firstLetter = (userEmail ?? widget.email).isNotEmpty
        ? (userEmail ?? widget.email)[0].toUpperCase()
        : '';
    return Scaffold(
      appBar: AppBar(
        title: Text('Parking Management'),
        backgroundColor: Colors.teal.shade500,
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _showBookingForm,
          ),
        ],
      ),
      drawer: Drawer(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: getReservations(),
          builder: (context, snapshot) {
            int totalSlots = 50;
            int reservedSlots = 0;
            int availableSlots = totalSlots;
            if (snapshot.hasData) {
              reservedSlots = snapshot.data!.length;
              availableSlots = totalSlots - reservedSlots;
            }
            return ListView(
              children: [
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal.shade900, Colors.teal.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  accountName: Text(userName ?? "Welcome!"),
                  accountEmail: Text(userEmail ?? widget.email),
                  currentAccountPicture: CircleAvatar(
                      backgroundColor: Colors.teal.shade100,
                      child: Text(
                        firstLetter,
                        style: TextStyle(fontSize: 45.0, color: Colors.teal, fontWeight: FontWeight.bold),
                      )
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.event_available, color: Colors.green),
                  title: Text('Available Slots: $availableSlots'),
                ),
                ListTile(
                  leading: Icon(Icons.event_busy, color: Colors.red),
                  title: Text('Reserved Slots: $reservedSlots'),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.history, color: Colors.blue),
                  title: Text('History'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => HistoryPage()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.note, color: Colors.orange), // Note icon
                  title: Text('Notes'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => WatchmanNotesPage()), // Navigate to NotesPage
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.black),
                  title: Text('Logout'),
                  onTap: _logout,
                ),
              ],
            );
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade100, Colors.teal.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _selectedIndex == 0
            ? _buildParkingSlots()
            : _selectedIndex == 1
            ? HistoryPage()
            : WatchmanNotesPage(),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Colors.teal.shade400,
        buttonBackgroundColor: Colors.teal.shade200,
        animationDuration: Duration(milliseconds: 300),
        items: [
          Icon(Icons.home, color: Colors.black),
          Icon(Icons.history, color: Colors.black),
          Icon(Icons.note, color: Colors.black),
        ],
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

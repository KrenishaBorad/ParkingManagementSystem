import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Map<String, List<Map<String, dynamic>>> slotHistoryMap = {};

  @override
  void initState() {
    super.initState();
    fetchParkingData();
  }

  Future<void> fetchParkingData() async {
    QuerySnapshot currentSnapshot =
    await _firestore.collection('current_reservations').get();
    QuerySnapshot pastSnapshot =
    await _firestore.collection('past_reservations').get();

    Map<String, List<Map<String, dynamic>>> tempMap = {};
    for (var doc in currentSnapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      String slot = data['slot'];
      tempMap.putIfAbsent(slot, () => []);
      tempMap[slot]!.add({
        'name': data['name'],
        'vehicle': data['vehicle'],
        'entryTime': data['entryTime'],
        'status': 'Currently Parked',
      });
    }

    for (var doc in pastSnapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      String slot = data['slot'];
      tempMap.putIfAbsent(slot, () => []);
      tempMap[slot]!.add({
        'name': data['name'],
        'vehicle': data['vehicle'],
        'entryTime': data['entryTime'],
        'exitTime': data['exitTime'],
        'status': 'Past Parking',
      });
    }

    setState(() {
      slotHistoryMap = tempMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 30),
              alignment: Alignment.center,
              child: Text(
                'Parking History by Slot',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade800,
                ),
              ),
            ),
            Expanded(
              child: slotHistoryMap.isEmpty
                  ? Center(
                child: Text(
                  'No Parking Records Found!',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
                  : RefreshIndicator(
                onRefresh: fetchParkingData,
                child: ListView.builder(
                  itemCount: slotHistoryMap.length,
                  itemBuilder: (context, index) {
                    String slot = slotHistoryMap.keys.elementAt(index);
                    List<Map<String, dynamic>> records =
                    slotHistoryMap[slot]!;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 4,
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.symmetric(
                              vertical: 8, horizontal: 16),
                          leading: Icon(Icons.local_parking,
                              color: Colors.teal),
                          title: Text(
                            slot,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          children: records.map((record) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0),
                              child: ListTile(
                                leading: Icon(
                                  record['status'] == 'Currently Parked'
                                      ? Icons.directions_car
                                      : Icons.history_toggle_off,
                                  color:
                                  record['status'] == 'Currently Parked'
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                                title: Text(
                                  '${record['name']} - ${record['vehicle']}',
                                  style: TextStyle(fontSize: 16),
                                ),
                                subtitle: Text(
                                  'Entry: ${record['entryTime']}' +
                                      (record['exitTime'] != null
                                          ? '\nExit: ${record['exitTime']}'
                                          : ''),
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

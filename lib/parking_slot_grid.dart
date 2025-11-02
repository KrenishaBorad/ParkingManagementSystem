import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

typedef VoidCallback = void Function();

class SlotGrid extends StatefulWidget {
  final bool isAdmin;
  final bool isUser;
  final VoidCallback? onBookingUpdated;

  const SlotGrid({
    Key? key,
    this.isAdmin = false,
    this.isUser = false,
    this.onBookingUpdated,
  }) : super(key: key);

  @override
  _SlotGridState createState() => _SlotGridState();
}

class _SlotGridState extends State<SlotGrid> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> getReservations() async {
    QuerySnapshot querySnapshot = await _firestore.collection('current_reservations').get();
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
    if (widget.onBookingUpdated != null) {
      widget.onBookingUpdated!();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
                color: isReserved ? Colors.red.shade400 : Colors.green.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(slot,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text(
                      isReserved ? 'Reserved' : 'Available',
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                    if (widget.isAdmin && isReserved) ...[
                      SizedBox(height: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        ),
                        icon: Icon(Icons.delete),
                        label: Text("Remove"),
                        onPressed: () => _removeParkingSlot(slot),
                      ),
                    ]
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

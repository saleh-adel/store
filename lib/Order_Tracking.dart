import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text("طلباتي")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('orders').where('userId', isEqualTo: user?.uid).snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var order = snapshot.data!.docs[index];
              return ListTile(
                title: Text("طلب بتاريخ: ${order['createdAt']?.toDate()}"),
                subtitle: Text("الحالة: ${order['status']}"),
                trailing: Icon(
                  order['status'] == 'مقبول' ? Icons.check_circle : Icons.hourglass_empty,
                  color: order['status'] == 'مقبول' ? Colors.green : Colors.orange,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
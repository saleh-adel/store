import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _placeOrder(BuildContext context, CartProvider cart) async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('orders').add({
      'userId': user?.uid,
      'customerName': user?.displayName ?? "عميل مجهول",
      'items': cart.items.values.map((i) => {'name': i.name, 'qty': i.quantity, 'price': i.price}).toList(),
      'total': cart.totalAmount,
      'status': 'قيد الانتظار',
      'createdAt': FieldValue.serverTimestamp(),
    });
    cart.clearCart();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم إرسال طلبك بنجاح!")));
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text("سلتي")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (context, i) => ListTile(
                title: Text(cart.items.values.toList()[i].name),
                subtitle: Text("الكمية: ${cart.items.values.toList()[i].quantity}"),
                trailing: Text("${cart.items.values.toList()[i].price} SAR"),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _placeOrder(context, cart),
            child: Text("تأكيد الطلب بقيمة ${cart.totalAmount} SAR"),
          )
        ],
      ),
    );
  }
}
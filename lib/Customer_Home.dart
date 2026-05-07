import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';

class CustomerProductsScreen extends StatelessWidget {
  const CustomerProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // التعديل هنا: appBar بدلاً من app_bar
      appBar: AppBar(
        title: const Text("المنتجات"),
        backgroundColor: Colors.amber, // لون جميل متناسق مع المشروع
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("لا توجد منتجات حالياً"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var p = snapshot.data!.docs[index];

              // تحويل البيانات بشكل آمن
              String imageUrl = p['image'] ?? '';
              String productName = p['name'] ?? 'منتج بدون اسم';
              double price = double.tryParse(p['price'].toString()) ?? 0.0;

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(productName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("SAR $price", style: const TextStyle(color: Colors.green)),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart, color: Colors.amber),
                      onPressed: () {
                        // إضافة المنتج للسلة باستخدام الـ Provider
                        Provider.of<CartProvider>(context, listen: false).addItem(p.id, productName, price);

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("تمت الإضافة للسلة"),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
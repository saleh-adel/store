import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';
import 'add_product_screen.dart';
import 'orders_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // 1. دالة تأكيد الحذف النهائي
  void _confirmDelete(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد من حذف هذا المنتج نهائياً؟ لا يمكنك التراجع عن هذا الإجراء."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('products').doc(docId).delete();
              if (!mounted) return;
              Navigator.pop(context); // إغلاق حوار التأكيد
              Navigator.pop(context); // إغلاق حوار التعديل
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم حذف المنتج بنجاح")));
            },
            child: const Text("حذف الآن", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 2. دالة إظهار نافذة التعديل (محدثة لتشمل زر الحذف)
  void _showEditDialog(DocumentSnapshot doc) {
    final nameEdit = TextEditingController(text: doc['name']);
    final priceEdit = TextEditingController(text: doc['price']);
    final descEdit = TextEditingController(text: doc['description'] ?? '');
    final qtyEdit = TextEditingController(text: doc['quantity']?.toString() ?? '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("تعديل المنتج"),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(doc.id),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameEdit, decoration: const InputDecoration(labelText: "الاسم")),
              TextField(controller: priceEdit, decoration: const InputDecoration(labelText: "السعر"), keyboardType: TextInputType.number),
              TextField(controller: qtyEdit, decoration: const InputDecoration(labelText: "الكمية"), keyboardType: TextInputType.number),
              TextField(controller: descEdit, decoration: const InputDecoration(labelText: "الوصف"), maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('products').doc(doc.id).update({
                'name': nameEdit.text,
                'price': priceEdit.text,
                'description': descEdit.text,
                'quantity': int.tryParse(qtyEdit.text) ?? 0,
              });
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text("تحديث"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("لوحة تحكم الشهاب فون"),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.amber),
              child: Center(child: Text("القائمة الرئيسية", style: TextStyle(fontSize: 20))),
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text("المنتجات"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text("الطلبات"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersScreen()));
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("تسجيل الخروج"),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (!mounted) return;
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              },
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("لا توجد منتجات متاحة حالياً"));

          var allDocs = snapshot.data!.docs;
          var categories = allDocs.map((doc) => doc['category'].toString()).toSet().toList();

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              String cat = categories[index];
              var categoryProducts = allDocs.where((doc) => doc['category'] == cat).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: Text(cat, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ),
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categoryProducts.length,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemBuilder: (context, i) {
                        var p = categoryProducts[i];
                        return GestureDetector(
                          onTap: () => _showEditDialog(p),
                          child: Container(
                            width: 185,
                            margin: const EdgeInsets.only(right: 12, bottom: 10),
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Image.network(p['image'], width: double.infinity, fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, size: 40))),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 4),
                                        Text("SAR ${p['price']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                                        Text("الكمية: ${p['quantity'] ?? 0}", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                        const SizedBox(height: 5),
                                        Text(p['description'] ?? '',
                                            style: const TextStyle(fontSize: 10, color: Colors.black54),
                                            maxLines: 2, overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen()));
        },
        label: const Text("إضافة منتج جديد"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.amber,
      ),
    );
  }
}
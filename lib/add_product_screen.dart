import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _descController = TextEditingController(); // متحكم الوصف
  final TextEditingController _quantityController = TextEditingController(); // متحكم الكمية

  final List<String> categories = ["جوالات", "إكسسوارات", "قطع غيار", "أخرى"];
  String mainCat = "جوالات";
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _descController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    // التحقق من كافة الحقول الجديدة
    if (_nameController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty ||
        _imageUrlController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty ||
        _quantityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إكمال جميع الحقول بما في ذلك الوصف والكمية")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('products').add({
        'name': _nameController.text.trim(),
        'price': _priceController.text.trim(),
        'description': _descController.text.trim(), // حفظ الوصف
        'quantity': int.tryParse(_quantityController.text.trim()) ?? 0, // حفظ الكمية كرقم
        'category': mainCat,
        'image': _imageUrlController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم إضافة المنتج بنجاح")),
      );
      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حدث خطأ أثناء الحفظ: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إضافة منتج جديد"),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معاينة الصورة
            Center(
              child: Container(
                height: 140, width: 140,
                decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.amber.withOpacity(0.3))
                ),
                child: _imageUrlController.text.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    _imageUrlController.text,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.red),
                  ),
                )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 50, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),

            const Text("معلومات المنتج الأساسية", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            TextField(
              controller: _imageUrlController,
              decoration: const InputDecoration(labelText: "رابط الصورة", border: OutlineInputBorder(), prefixIcon: Icon(Icons.link)),
              onChanged: (v) => setState(() {}),
            ),
            const SizedBox(height: 10),

            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "اسم المنتج", border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_bag))
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: TextField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: "السعر", border: OutlineInputBorder(), prefixIcon: Icon(Icons.price_change)),
                      keyboardType: TextInputType.number
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                      controller: _quantityController,
                      decoration: const InputDecoration(labelText: "الكمية المتوفرة", border: OutlineInputBorder(), prefixIcon: Icon(Icons.onetwothree)),
                      keyboardType: TextInputType.number
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // حقل الوصف الجديد
            TextField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: "وصف المنتج (التفاصيل)",
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description)
                )
            ),
            const SizedBox(height: 15),

            const Text("تصنيف المنتج:", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(5)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: mainCat,
                  isExpanded: true,
                  items: categories.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                  onChanged: (val) => setState(() => mainCat = val!),
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              onPressed: _saveProduct,
              child: const Text("نشر المنتج", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddRecipeModule extends StatefulWidget {
  const AddRecipeModule({super.key});
  @override
  State<AddRecipeModule> createState() => _AddRecipeModuleState();
}

class _AddRecipeModuleState extends State<AddRecipeModule> {
  final _titleCtrl = TextEditingController();
  final _ingCtrl = TextEditingController();
  final _instCtrl = TextEditingController();
  String? _img;
  String? _sel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 20 : 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Create New Dish', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
                  const SizedBox(height: 30),
                  GestureDetector(
                    onTap: () async {
                      final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 25);
                      if (x != null) {
                        final b = await x.readAsBytes();
                        setState(() => _img = base64Encode(b));
                      }
                    },
                    child: Container(
                      height: 250, width: double.infinity,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
                      child: _img == null ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, size: 50, color: Colors.grey), SizedBox(height: 10), Text('Upload Food Photo', style: TextStyle(color: Colors.grey))]) : ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.memory(base64Decode(_img!), fit: BoxFit.cover)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                    builder: (context, snap) {
                      if (!snap.hasData) return const CircularProgressIndicator();
                      return DropdownButtonFormField<String>(
                        value: _sel,
                        hint: const Text('Select Category'),
                        items: snap.data!.docs.map((doc) => DropdownMenuItem(value: doc['name'] as String, child: Text(doc['name']))).toList(),
                        onChanged: (v) => setState(() => _sel = v),
                        decoration: InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: 'Dish Title', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
                  const SizedBox(height: 15),
                  TextField(controller: _ingCtrl, maxLines: 4, decoration: InputDecoration(labelText: 'Ingredients', alignLabelWithHint: true, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
                  const SizedBox(height: 15),
                  TextField(controller: _instCtrl, maxLines: 6, decoration: InputDecoration(labelText: 'Instructions', alignLabelWithHint: true, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD35400), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: () async {
                      if (_img == null || _titleCtrl.text.isEmpty || _sel == null) {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add an image, title, and category!')));
                         return;
                      }
                      await FirebaseFirestore.instance.collection('recipes').add({
                        'title': _titleCtrl.text.trim(), 
                        'ingredients': _ingCtrl.text.trim(),
                        'instructions': _instCtrl.text.trim(), 
                        'image_data': _img, 
                        'category': _sel, 
                        'timestamp': FieldValue.serverTimestamp()
                      });
                      _titleCtrl.clear(); _ingCtrl.clear(); _instCtrl.clear(); setState(() { _img = null; _sel = null; });
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recipe Saved!'), backgroundColor: Colors.green));
                    },
                    child: const Text('Publish Recipe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    );
  }
}
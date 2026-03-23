import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageRecipesModule extends StatefulWidget {
  const ManageRecipesModule({super.key});

  @override
  State<ManageRecipesModule> createState() => _ManageRecipesModuleState();
}

class _ManageRecipesModuleState extends State<ManageRecipesModule> {
  String selectedCategory = "All Recipes"; 

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      bool isMobile = constraints.maxWidth < 700;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(isMobile ? 20 : 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recipe Inventory',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFD35400)),
                ),
                const SizedBox(height: 20),
                

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();


                    List<String> categories = ["All Recipes"];
                    categories.addAll(snapshot.data!.docs.map((doc) => doc['name'] as String).toList());

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          bool isSelected = selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: isSelected,
                              onSelected: (bool selected) {
                                setState(() {
                                  selectedCategory = cat;
                                });
                              },
                              selectedColor: const Color(0xFFD35400),
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected ? const Color(0xFFD35400) : Colors.orange.shade100,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(

              stream: selectedCategory == "All Recipes"
                  ? FirebaseFirestore.instance.collection('recipes').orderBy('timestamp', descending: true).snapshots()
                  : FirebaseFirestore.instance
                      .collection('recipes')
                      .where('category', isEqualTo: selectedCategory)
                      .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text("No recipes found for '$selectedCategory'", style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: 10),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 350,
                      mainAxisSpacing: 25,
                      crossAxisSpacing: 25,
                      mainAxisExtent: isMobile ? 280 : 300),
                  itemCount: snap.data!.docs.length,
                  itemBuilder: (context, i) => RecipeCard(doc: snap.data!.docs[i]),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class RecipeCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  const RecipeCard({super.key, required this.doc});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Recipe?'),
        content: const Text('This action cannot be undone. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              onPressed: () {
                doc.reference.delete();
                Navigator.pop(context);
              },
              child: const Text('Delete')),
        ],
      ),
    );
  }

  void _showRecipeModal(BuildContext context) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final String cat = d.containsKey('category') && d['category'] != null ? d['category'] : 'Uncategorized';
    final String title = d.containsKey('title') ? d['title'] : 'Untitled';
    final String? imageData = d.containsKey('image_data') ? d['image_data'] : null;
    final String ingredients = d.containsKey('ingredients') ? d['ingredients'] : '';
    final String instructions = d.containsKey('instructions') ? d['instructions'] : (d.containsKey('description') ? d['description'] : '');

    TextEditingController titleCtrl = TextEditingController(text: title);
    TextEditingController ingCtrl = TextEditingController(text: ingredients);
    TextEditingController instCtrl = TextEditingController(text: instructions);
    String? selectedCat = cat;

    showDialog(
        context: context,
        builder: (context) {
          bool isEditing = false;
          bool isSaving = false;

          return StatefulBuilder(builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                width: 600,
                constraints: const BoxConstraints(maxHeight: 800),
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: imageData != null
                          ? Image.memory(base64Decode(imageData), fit: BoxFit.cover)
                          : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey, size: 50)),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: isEditing
                            ? _buildEditMode(titleCtrl, ingCtrl, instCtrl, selectedCat, (val) => setState(() => selectedCat = val))
                            : _buildViewMode(title, cat, ingredients, instructions),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                      decoration: BoxDecoration(color: Colors.grey.shade50, border: Border(top: BorderSide(color: Colors.grey.shade200))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isEditing) ...[
                            TextButton(onPressed: () => setState(() => isEditing = false), child: const Text('Cancel')),
                            const SizedBox(width: 15),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD35400),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      setState(() => isSaving = true);
                                      await doc.reference.update({
                                        'title': titleCtrl.text.trim(),
                                        'ingredients': ingCtrl.text.trim(),
                                        'instructions': instCtrl.text.trim(),
                                        'category': selectedCat,
                                      });
                                      if (context.mounted) Navigator.pop(context);
                                    },
                              child: isSaving
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Save Changes'),
                            ),
                          ] else ...[
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Colors.grey))),
                            const SizedBox(width: 15),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD35400),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                              onPressed: () => setState(() => isEditing = true),
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit Recipe'),
                            ),
                          ]
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          });
        });
  }

  Widget _buildViewMode(String title, String cat, String ing, String inst) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 10),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(8)),
              child: Text(cat, style: const TextStyle(color: Color(0xFFD35400), fontSize: 13, fontWeight: FontWeight.bold))),
          const SizedBox(height: 30),
          if (ing.isNotEmpty) ...[
            const Text('Ingredients', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFD35400))),
            const Divider(),
            const SizedBox(height: 10),
            Text(ing, style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87)),
            const SizedBox(height: 30),
          ],
          const Text('Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFD35400))),
          const Divider(),
          const SizedBox(height: 10),
          Text(inst, style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildEditMode(TextEditingController tCtrl, TextEditingController ingCtrl, TextEditingController instCtrl, String? selCat,
      Function(String?) onCatChanged) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Recipe Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
          const SizedBox(height: 20),
          TextField(
              controller: tCtrl,
              decoration: InputDecoration(
                  labelText: 'Recipe Title',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
          const SizedBox(height: 15),
          StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('categories').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const CircularProgressIndicator();
                List<String> catNames = snap.data!.docs.map((doc) => doc['name'] as String).toList();
                if (selCat != null && !catNames.contains(selCat)) catNames.add(selCat);
                return DropdownButtonFormField<String>(
                  value: selCat,
                  decoration: InputDecoration(
                      labelText: 'Category',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
                  items: catNames.map((name) => DropdownMenuItem(value: name, child: Text(name))).toList(),
                  onChanged: onCatChanged,
                );
              }),
          const SizedBox(height: 15),
          TextField(
              controller: ingCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                  labelText: 'Ingredients',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
          const SizedBox(height: 15),
          TextField(
              controller: instCtrl,
              maxLines: 6,
              decoration: InputDecoration(
                  labelText: 'Step-by-step Instructions',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final String cat = d.containsKey('category') && d['category'] != null ? d['category'] : 'Uncategorized';
    final String title = d.containsKey('title') ? d['title'] : 'Untitled';
    final String? imageData = d.containsKey('image_data') ? d['image_data'] : null;

    return Container(
      decoration:
          BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))]),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _showRecipeModal(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: imageData != null
                        ? Image.memory(base64Decode(imageData), width: double.infinity, fit: BoxFit.cover)
                        : Container(color: Colors.grey[200], width: double.infinity, child: const Icon(Icons.fastfood, color: Colors.grey, size: 50)),
                  )),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(8)),
                            child: Text(cat, style: const TextStyle(color: Color(0xFFD35400), fontSize: 10, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _confirmDelete(context),
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)]),
                  child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

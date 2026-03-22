import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModule extends StatefulWidget {
  const CategoryModule({super.key});
  @override
  State<CategoryModule> createState() => _CategoryModuleState();
}

class _CategoryModuleState extends State<CategoryModule> {
  final _c = TextEditingController();

  Widget _buildInputField() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))]),
      child: TextField(
        controller: _c, 
        decoration: InputDecoration(
          hintText: 'New Category Name', 
          filled: true, fillColor: Colors.white, 
          prefixIcon: const Icon(Icons.category, color: Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
        )
      ),
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton.icon(
      onPressed: () {
        if (_c.text.isEmpty) return;
        FirebaseFirestore.instance.collection('categories').add({'name': _c.text.trim()});
        _c.clear();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD35400), 
        foregroundColor: Colors.white, 
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 18), 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
      ),
      icon: const Icon(Icons.add),
      label: const Text('Add Category', style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(isMobile ? 20 : 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Food Categories', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
                  const SizedBox(height: 20),
                  
                  if (isMobile) ...[
                    _buildInputField(),
                    const SizedBox(height: 15),
                    SizedBox(width: double.infinity, child: _buildAddButton()),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(child: _buildInputField()),
                        const SizedBox(width: 15),
                        _buildAddButton(),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  if (snap.data!.docs.isEmpty) return const Center(child: Text("No categories added yet.", style: TextStyle(color: Colors.grey)));
                  
                  return GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: 10),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 350, 
                      mainAxisSpacing: 15, 
                      crossAxisSpacing: 15, 
                      mainAxisExtent: 75 
                    ),
                    itemCount: snap.data!.docs.length,
                    itemBuilder: (context, index) {
                      final doc = snap.data!.docs[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.orange.shade100, width: 1.5),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                        ),
                        child: Center(
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Color(0xFFFFF3E0), shape: BoxShape.circle),
                              child: const Icon(Icons.local_dining, color: Color(0xFFD35400), size: 20),
                            ),
                            title: Text(doc['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => doc.reference.delete(),
                              tooltip: 'Delete Category',
                            ),
                          ),
                        ),
                      );
                    }
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }
}
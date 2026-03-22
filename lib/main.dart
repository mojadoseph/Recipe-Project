import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCi3329yEdnOgu6_emtXyAJhdFrtggbqto",
      appId: "1:349689748804:web:5699322f5f4ecb3bc3cb11",
      messagingSenderId: "349689748804",
      projectId: "recipeadmin-714ca",
      authDomain: "recipeadmin-714ca.firebaseapp.com",
      storageBucket: "recipeadmin-714ca.firebasestorage.app",
    ),
  );
  runApp(const RecipeAdminApp());
}

class RecipeAdminApp extends StatelessWidget {
  const RecipeAdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFFD35400),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD35400)),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const LoginScreen(),
    );
  }
}

// --- LOGIN SCREEN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  Future<void> _tryLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final query = await FirebaseFirestore.instance
          .collection('admins')
          .where('username', isEqualTo: _userController.text.trim())
          .where('password', isEqualTo: _passController.text.trim())
          .get();

      if (query.docs.isNotEmpty) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainDashboard()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Credentials'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2E9),
      body: Center(
        child: SingleChildScrollView(
          child: LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 850;
              return Container(
                width: isWide ? 1000 : 450,
                margin: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 40)],
                ),
                child: IntrinsicHeight(
                  child: isWide 
                    ? Row(children: [Expanded(child: _buildBranding(true)), Expanded(child: _buildLoginForm())])
                    : Column(children: [_buildBranding(false), _buildLoginForm()]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBranding(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(50),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFD35400), Color(0xFFE67E22)]),
        borderRadius: isWide 
          ? const BorderRadius.only(topLeft: Radius.circular(30), bottomLeft: Radius.circular(30))
          : const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, color: Colors.white, size: 80),
          const SizedBox(height: 10),
          Text('Welcome to', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22)),
          Text('ChefAdmin', style: GoogleFonts.lobster(color: Colors.white, fontSize: 45)),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.all(50),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const Text('ADMIN ACCESS', style: TextStyle(color: Color(0xFFD35400), fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _input(_userController, Icons.person_outline, 'Username'),
            const SizedBox(height: 15),
            _input(_passController, Icons.lock_outline, 'Password', isPass: true),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD35400),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoading ? null : _tryLogin,
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('LOGIN'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, IconData i, String l, {bool isPass = false}) {
    return TextFormField(
      controller: c,
      obscureText: isPass,
      decoration: InputDecoration(
        prefixIcon: Icon(i, color: const Color(0xFFD35400)),
        hintText: l,
        filled: true,
        fillColor: const Color(0xFFFFF3E0),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}

// --- MAIN DASHBOARD & NAVBAR ---
class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});
  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _idx = 0;

  void _navigateTo(int index) {
    setState(() => _idx = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeModule(onNavigate: _navigateTo),
      const ManageRecipesModule(),
      const AddRecipeModule(),
      const CategoryModule()
    ];

    bool isMobile = MediaQuery.of(context).size.width < 1000;
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2E9),
      drawer: isMobile ? Drawer(child: _sideMenu()) : null,
      appBar: isMobile ? AppBar(
        backgroundColor: const Color(0xFFD35400), 
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('ChefAdmin', style: GoogleFonts.lobster(color: Colors.white, fontSize: 24)),
      ) : null,
      body: Row(
        children: [
          if (!isMobile) Container(
            width: 260, 
            height: double.infinity,
            decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(2, 0))]), 
            child: _sideMenu()
          ),
          Expanded(child: pages[_idx]),
        ],
      ),
    );
  }

  Widget _sideMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 40),
        Center(
          child: Column(
            children: [
              const CircleAvatar(radius: 40, backgroundColor: Color(0xFFD35400), child: Icon(Icons.restaurant_menu, color: Colors.white, size: 35)),
              const SizedBox(height: 15),
              Text('ChefAdmin', style: GoogleFonts.lobster(fontSize: 28, color: const Color(0xFFD35400))),
            ],
          ),
        ),
        const SizedBox(height: 40),
        _navItem(0, 'Home', Icons.dashboard_rounded),
        _navItem(1, 'Recipe Inventory', Icons.grid_view_rounded),
        _navItem(2, 'Create New Dish', Icons.add_circle_outline),
        _navItem(3, 'Food Categories', Icons.category_outlined),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ),
      ],
    );
  }

  Widget _navItem(int i, String l, IconData ico) {
    bool sel = _idx == i;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        selected: sel,
        selectedTileColor: const Color(0xFFFFF3E0), 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(ico, color: sel ? const Color(0xFFD35400) : Colors.grey),
        title: Text(l, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.w500, color: sel ? const Color(0xFFD35400) : Colors.black87)),
        onTap: () { 
          _navigateTo(i);
          if (MediaQuery.of(context).size.width < 1000) Navigator.pop(context); 
        },
      ),
    );
  }
}

// --- HOME DASHBOARD MODULE ---
class HomeModule extends StatelessWidget {
  final Function(int) onNavigate;
  const HomeModule({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        const Text('Welcome back, Chef!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
        const SizedBox(height: 5),
        const Text('Here is what is happening with your recipes today.', style: TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 40),
        
        Row(
          children: [
            Expanded(child: _statCard('Total Recipes', Icons.restaurant, const Color(0xFFE67E22), 'recipes')),
            const SizedBox(width: 20),
            Expanded(child: _statCard('Categories', Icons.category, const Color(0xFF3498DB), 'categories')),
            const Spacer(flex: 2),
          ],
        ),
        const SizedBox(height: 50),
        
        const Text('Quick Actions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 20),
        
        LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 700;
            return isMobile 
              ? Column(
                  children: [
                    _actionCard('Add New Dish', 'Create and publish a recipe', Icons.add, const Color(0xFFD35400), () => onNavigate(2)),
                    const SizedBox(height: 15),
                    _actionCard('View Inventory', 'Manage existing recipes', Icons.list_alt, const Color(0xFFE67E22), () => onNavigate(1)),
                    const SizedBox(height: 15),
                    _actionCard('Edit Categories', 'Organize food groups', Icons.label_important_outline, const Color(0xFFA04000), () => onNavigate(3)),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _actionCard('Add New Dish', 'Create and publish a recipe', Icons.add, const Color(0xFFD35400), () => onNavigate(2))),
                    const SizedBox(width: 20),
                    Expanded(child: _actionCard('View Inventory', 'Manage existing recipes', Icons.list_alt, const Color(0xFFE67E22), () => onNavigate(1))),
                    const SizedBox(width: 20),
                    Expanded(child: _actionCard('Edit Categories', 'Organize food groups', Icons.label_important_outline, const Color(0xFFA04000), () => onNavigate(3))),
                  ],
                );
          },
        ),
      ],
    );
  }

  Widget _statCard(String title, IconData icon, Color iconColor, String collectionName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection(collectionName).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Text('...', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                  return Text('${snapshot.data!.docs.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                },
              ),
              Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionCard(String title, String subtitle, IconData icon, Color bgColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: bgColor.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))]),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(icon, color: bgColor, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// --- INVENTORY MODULE ---
class ManageRecipesModule extends StatelessWidget {
  const ManageRecipesModule({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(padding: EdgeInsets.all(40), child: Text('Recipe Inventory', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFD35400)))),
        Expanded(
          child: StreamBuilder(
            stream: FirebaseFirestore.instance.collection('recipes').orderBy('timestamp', descending: true).snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot> snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              if (snap.data!.docs.isEmpty) return const Center(child: Text("No recipes found. Add one!"));
              return GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 350, mainAxisSpacing: 25, crossAxisSpacing: 25, childAspectRatio: 0.85
                ),
                itemCount: snap.data!.docs.length,
                itemBuilder: (context, i) => RecipeCard(doc: snap.data!.docs[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- RECIPE CARD (NO HOVER - CLICKS OPEN MODAL) ---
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
            onPressed: () { doc.reference.delete(); Navigator.pop(context); }, 
            child: const Text('Delete')
          ),
        ],
      ),
    );
  }

  // UPDATED MODAL: SEPARATED INGREDIENTS AND INSTRUCTIONS
  void _showRecipeModal(BuildContext context) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final String cat = d.containsKey('category') && d['category'] != null ? d['category'] : 'Uncategorized';
    final String title = d.containsKey('title') ? d['title'] : 'Untitled';
    final String? imageData = d.containsKey('image_data') ? d['image_data'] : null;
    
    // Safely fetch separated data (Fallback to description if ingredients is missing for old recipes)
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

        return StatefulBuilder(
          builder: (context, setState) {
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
                    // Header Image
                    SizedBox(
                      height: 220, width: double.infinity,
                      child: imageData != null 
                        ? Image.memory(base64Decode(imageData), fit: BoxFit.cover)
                        : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey, size: 50)),
                    ),
                    
                    // Modal Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: isEditing 
                          ? _buildEditMode(titleCtrl, ingCtrl, instCtrl, selectedCat, (val) => setState(() => selectedCat = val))
                          : _buildViewMode(title, cat, ingredients, instructions),
                      ),
                    ),

                    // Footer Buttons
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
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD35400), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                              onPressed: isSaving ? null : () async {
                                setState(() => isSaving = true);
                                await doc.reference.update({
                                  'title': titleCtrl.text.trim(),
                                  'ingredients': ingCtrl.text.trim(),
                                  'instructions': instCtrl.text.trim(),
                                  'category': selectedCat,
                                });
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Save Changes'),
                            ),
                          ] else ...[
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Colors.grey))),
                            const SizedBox(width: 15),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD35400), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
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
          }
        );
      }
    );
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
            child: Text(cat, style: const TextStyle(color: Color(0xFFD35400), fontSize: 13, fontWeight: FontWeight.bold))
          ),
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

  Widget _buildEditMode(TextEditingController tCtrl, TextEditingController ingCtrl, TextEditingController instCtrl, String? selCat, Function(String?) onCatChanged) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Recipe Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
          const SizedBox(height: 20),
          TextField(controller: tCtrl, decoration: InputDecoration(labelText: 'Recipe Title', filled: true, fillColor: Colors.grey.shade100, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
          const SizedBox(height: 15),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('categories').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const CircularProgressIndicator();
              List<String> catNames = snap.data!.docs.map((doc) => doc['name'] as String).toList();
              if (selCat != null && !catNames.contains(selCat)) catNames.add(selCat);
              return DropdownButtonFormField<String>(
                value: selCat,
                decoration: InputDecoration(labelText: 'Category', filled: true, fillColor: Colors.grey.shade100, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
                items: catNames.map((name) => DropdownMenuItem(value: name, child: Text(name))).toList(),
                onChanged: onCatChanged,
              );
            }
          ),
          const SizedBox(height: 15),
          TextField(controller: ingCtrl, maxLines: 4, decoration: InputDecoration(labelText: 'Ingredients (one per line recommended)', filled: true, fillColor: Colors.grey.shade100, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
          const SizedBox(height: 15),
          TextField(controller: instCtrl, maxLines: 6, decoration: InputDecoration(labelText: 'Step-by-step Instructions', filled: true, fillColor: Colors.grey.shade100, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final cat = d.containsKey('category') && d['category'] != null ? d['category'] : 'Uncategorized';
    final title = d.containsKey('title') ? d['title'] : 'Untitled';
    final imageData = d.containsKey('image_data') ? d['image_data'] : null;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20), 
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))]
      ),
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
                    )
                  ),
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
                          child: Text(cat, style: const TextStyle(color: Color(0xFFD35400), fontSize: 10, fontWeight: FontWeight.bold))
                        ),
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

// --- ADD NEW DISH MODULE (SEPARATED FIELDS) ---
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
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
}

// --- CATEGORY MODULE ---
class CategoryModule extends StatefulWidget {
  const CategoryModule({super.key});
  @override
  State<CategoryModule> createState() => _CategoryModuleState();
}

class _CategoryModuleState extends State<CategoryModule> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Food Categories', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: TextField(controller: _c, decoration: InputDecoration(hintText: 'New Category Name', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)))),
              const SizedBox(width: 15),
              ElevatedButton(
                onPressed: () {
                  if (_c.text.isEmpty) return;
                  FirebaseFirestore.instance.collection('categories').add({'name': _c.text.trim()});
                  _c.clear();
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD35400), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection('categories').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                return Wrap(
                  spacing: 10, runSpacing: 10,
                  children: snap.data!.docs.map((doc) => Chip(
                    label: Text(doc['name']),
                    onDeleted: () => doc.reference.delete(),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFFFE0B2)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  )).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
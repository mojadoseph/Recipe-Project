import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'home_module.dart';
import 'manage_recipes_module.dart';
import 'add_recipe_module.dart';
import 'category_module.dart';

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
    return SingleChildScrollView(
      child: Column(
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
          const SizedBox(height: 40),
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
      ),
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
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeModule extends StatelessWidget {
  final Function(int) onNavigate;
  const HomeModule({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        
        return ListView(
          padding: EdgeInsets.all(isMobile ? 20 : 40),
          children: [
            const Text('Welcome back, Chef!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFD35400))),
            const SizedBox(height: 5),
            const Text('Here is what is happening with your recipes today.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 40),
            
            if (isMobile) ...[
              _statCard('Total Recipes', Icons.restaurant, const Color(0xFFE67E22), 'recipes'),
              const SizedBox(height: 15),
              _statCard('Categories', Icons.category, const Color(0xFF3498DB), 'categories'),
            ] else ...[
              Row(
                children: [
                  Expanded(child: _statCard('Total Recipes', Icons.restaurant, const Color(0xFFE67E22), 'recipes')),
                  const SizedBox(width: 20),
                  Expanded(child: _statCard('Categories', Icons.category, const Color(0xFF3498DB), 'categories')),
                  const Spacer(flex: 2),
                ],
              ),
            ],
            
            const SizedBox(height: 50),
            const Text('Quick Actions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 20),
            
            if (isMobile) ...[
              _actionCard('Add New Dish', 'Create and publish a recipe', Icons.add, const Color(0xFFD35400), () => onNavigate(2)),
              const SizedBox(height: 15),
              _actionCard('View Inventory', 'Manage existing recipes', Icons.list_alt, const Color(0xFFE67E22), () => onNavigate(1)),
              const SizedBox(height: 15),
              _actionCard('Edit Categories', 'Organize food groups', Icons.label_important_outline, const Color(0xFFA04000), () => onNavigate(3)),
            ] else ...[
              Row(
                children: [
                  Expanded(child: _actionCard('Add New Dish', 'Create and publish a recipe', Icons.add, const Color(0xFFD35400), () => onNavigate(2))),
                  const SizedBox(width: 20),
                  Expanded(child: _actionCard('View Inventory', 'Manage existing recipes', Icons.list_alt, const Color(0xFFE67E22), () => onNavigate(1))),
                  const SizedBox(width: 20),
                  Expanded(child: _actionCard('Edit Categories', 'Organize food groups', Icons.label_important_outline, const Color(0xFFA04000), () => onNavigate(3))),
                ],
              ),
            ],
          ],
        );
      },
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection(collectionName).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Text('...', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                    return Text('${snapshot.data!.docs.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                  },
                ),
                Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
              ],
            ),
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
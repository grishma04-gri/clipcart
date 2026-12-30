import 'package:flutter/material.dart';
import 'package:login/profile_screen.dart';
import 'package:login/view/add_product_screen.dart';
import 'package:login/view/dashboard/categories_screen.dart';
import 'package:login/view/dashboard/home_screen.dart';
import 'package:login/view/dashboard/search_filter_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final PageController _controller = PageController();

  void _onTabTapped(int index) {
    if (index == 2) {
      // Middle "+" button launches Add Product screen cleanly
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ManageProductScreen()),
      );
      return;
    }
    setState(() {
      _selectedIndex = index;
      _controller.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          HomeScreen(
            onNavigateTab: (targetIndex) => _onTabTapped(targetIndex),
          ),
          const SearchFilterScreen(),
          const SizedBox(), // Placeholder for middle "+" tab
          CategoriesScreen(
            onSelectCategory: (cat) => _onTabTapped(1), // Switch to Search tab with filter applied
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.pinkAccent,
          unselectedItemColor: Colors.black87,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 28),
              activeIcon: Icon(Icons.home, size: 28, color: Colors.pinkAccent),
              label: "Home",
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined, size: 28),
              activeIcon: Icon(Icons.search, size: 28, color: Colors.pinkAccent),
              label: "Search",
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.pinkAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
              label: "Add",
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined, size: 26),
              activeIcon: Icon(Icons.grid_view, size: 26, color: Colors.pinkAccent),
              label: "Categories",
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline, size: 28),
              activeIcon: Icon(Icons.person, size: 28, color: Colors.pinkAccent),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

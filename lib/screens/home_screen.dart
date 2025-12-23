import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/chanting_provider.dart';
import '../models/mantra.dart'; 
import 'chanting_screen.dart';
import 'auth/login_screen.dart'; 
import 'progress_screen.dart'; // Add this line
// ignore: unused_import
import 'streaks_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? user;
  String displayName = "Devotee";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user!.reload(); 
      user = FirebaseAuth.instance.currentUser; 
      if (mounted) {
        setState(() {
          if (user?.displayName != null && user!.displayName!.isNotEmpty) {
            displayName = user!.displayName!;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = user?.photoURL;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E0), 
      
      // --- APP BAR ---
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
              child: photoUrl == null 
                  ? Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : "D", 
                      style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)
                    ) 
                  : null,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, $displayName",
                  style: const TextStyle(
                    color: Colors.deepOrange, 
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                const Text(
                  "Your Daily Sadhana", 
                  style: TextStyle(color: Colors.brown, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        
        actions: [
          Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.deepOrange, size: 32),
                onPressed: () {
                  Scaffold.of(context).openEndDrawer(); 
                },
              ),
            ),
          ),
        ],
      ),

      // --- SIDEBAR MENU (Right Side) ---
      endDrawer: Drawer(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), bottomLeft: Radius.circular(30))
        ),
        child: Column(
          children: [
            // --- UPDATED MENU HEADER (Centered) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center, // <--- CENTERED THIS
                children: [
                  CircleAvatar(
                    radius: 40, // Slightly larger avatar for the menu
                    backgroundColor: Colors.white,
                    backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                    child: photoUrl == null 
                        ? Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : "D", 
                            style: const TextStyle(color: Colors.deepOrange, fontSize: 32, fontWeight: FontWeight.bold)) 
                        : null,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    displayName,
                    textAlign: TextAlign.center, // Ensure text aligns center
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Keep Chanting! 🙏", 
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.brown)
                  ),
                ],
              ),
            ),

            // Menu Options
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildDrawerItem(Icons.bar_chart_rounded, "Progress", () {
                    Navigator.pop(context); // Close the drawer first
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const ProgressScreen()) // Navigate to Progress
                    );
                  }),
                  _buildDrawerItem(Icons.local_fire_department_rounded, "Streaks", () {
                    Navigator.pop(context); // Close Drawer
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const StreaksScreen()),
                    );
                  }),
                  const Divider(height: 40, color: Colors.orange),
                   _buildDrawerItem(Icons.settings_rounded, "Settings", () {
                    Navigator.pop(context);
                  }),
                ],
              ),
            ),

            // Logout
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: _buildDrawerItem(Icons.logout_rounded, "Logout", () async {
                 await FirebaseAuth.instance.signOut();
                 if (!context.mounted) return;
                 Navigator.of(context).pushAndRemoveUntil(
                   MaterialPageRoute(builder: (context) => const LoginScreen()), 
                   (route) => false,
                 );
              }, isDestructive: true),
            ),
          ],
        ),
      ),

      // --- MAIN BODY ---
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECTION HEADER (Centered) ---
              const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: Center( 
                  child: Text(
                    "Pick a Mantra", 
                    textAlign: TextAlign.center, // Explicitly align text center
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown)
                  ),
                ),
              ),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2, 
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85, 
                children: [
                  _buildModernCard(
                    context, 
                    title: "Gayatri Mantra",
                    subtitle: "Wisdom & Light",
                    icon: Icons.wb_sunny_rounded, 
                    fullText: "ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्",
                    mantraId: "gayatri",
                  ),
                  _buildModernCard(
                    context, 
                    title: "Shanti Mantra",
                    subtitle: "Peace & Calm",
                    icon: Icons.spa_rounded,
                    fullText: "ॐ असतो मा सद्गमय । तमसो मा ज्योतिर्गमय । मृत्योर्मा अमृतं गमय । ॐ शान्तिः शान्तिः शान्तिः ॥",
                    mantraId: "shanti",
                  ),
                  _buildModernCard(
                    context, 
                    title: "Hare Krishna",
                    subtitle: "Devotion",
                    icon: Icons.music_note_rounded,
                    fullText: "हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे हरे राम हरे राम राम राम हरे हरे",
                    mantraId: "hare_krishna",
                  ),
                  _buildModernCard(
                    context, 
                    title: "Radhe Radhe",
                    subtitle: "Divine Love",
                    icon: Icons.favorite_rounded,
                    fullText: "राधे राधे गोविन्द गोविन्द राधे । राधे राधे गोविन्द गोविन्द राधे ॥",
                    mantraId: "radhe_radhe",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive ? Colors.red.shade50 : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDestructive ? Colors.red : Colors.deepOrange, size: 22),
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontSize: 16, 
          fontWeight: FontWeight.w600, 
          color: isDestructive ? Colors.red : Colors.black87
        )
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget _buildModernCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon,
    required String fullText,
    required String mantraId
  }) {
    return GestureDetector(
      onTap: () {
        final newMantra = Mantra(id: mantraId, title: title, fullText: fullText);
        final provider = Provider.of<ChantingProvider>(context, listen: false);
        provider.setMantra(newMantra);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChantingScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30), 
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.orange.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
          border: Border.all(color: Colors.orange.shade100, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, 
          crossAxisAlignment: CrossAxisAlignment.center, 
          children: [
            Container(
              padding: const EdgeInsets.all(16), 
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.deepOrange, size: 48), 
            ),
            
            const SizedBox(height: 12),
            
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
                height: 1.1
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12, 
                fontWeight: FontWeight.w500,
                color: Colors.brown.shade300 
              ),
            ),
          ],
        ),
      ),
    );
  }
}
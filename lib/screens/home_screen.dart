import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/chanting_provider.dart';
import '../models/mantra.dart'; 
import 'chanting_screen.dart';

// --- FIX 1: ADD THIS IMPORT ---
// We need to tell the file where LoginScreen is located.
import 'auth/login_screen.dart'; 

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
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8, bottom: 8),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2), 
              boxShadow: [
                 // ignore: deprecated_member_use
                 BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5)
              ]
            ),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
              child: photoUrl == null 
                  ? Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : "D", 
                      style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)) 
                  : null,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Sanskrit Shloka",
              style: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              "Welcome, $displayName", 
              style: const TextStyle(
                color: Colors.white70, 
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                
                if (!context.mounted) return;

                // --- FIX 2: REMOVE 'const' & ENSURE IMPORT EXISTS ---
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()), 
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.redAccent,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0)
              ),
            ),
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFF9800), 
              Color(0xFFFFCC80), 
              Color(0xFFFFF3E0), 
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text("Vedic Mantras", 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black12, blurRadius: 2, offset: Offset(0,1))])),
                const SizedBox(height: 16),
                _buildMantraCard(
                  context, 
                  title: "Gayatri Mantra",
                  subtitle: "Om Bhur Bhuvah Svah...",
                  icon: Icons.wb_sunny_outlined,
                  fullText: "ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्",
                  mantraId: "gayatri",
                ),
                const SizedBox(height: 16),
                _buildMantraCard(
                  context, 
                  title: "Shanti Mantra",
                  subtitle: "Om Asato Ma Sadgamaya...",
                  icon: Icons.self_improvement,
                  fullText: "ॐ असतो मा सद्गमय । तमसो मा ज्योतिर्गमय । मृत्योर्मा अमृतं गमय । ॐ शान्तिः शान्तिः शान्तिः ॥",
                  mantraId: "shanti",
                ),
                const SizedBox(height: 24),
                const Text("Krishna Mantras", 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black12, blurRadius: 2, offset: Offset(0,1))])),
                const SizedBox(height: 16),
                _buildMantraCard(
                  context, 
                  title: "Hare Krishna",
                  subtitle: "Hare Krishna Hare Krishna...",
                  icon: Icons.music_note,
                  fullText: "हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे हरे राम हरे राम राम राम हरे हरे",
                  mantraId: "hare_krishna",
                ),
                const SizedBox(height: 16),
                _buildMantraCard(
                  context, 
                  title: "Radhe Radhe",
                  subtitle: "Radhe Radhe Govinda...",
                  icon: Icons.favorite_rounded, // Heart icon represents Bhakti
                  fullText: "राधे राधे गोविन्द गोविन्द राधे । राधे राधे गोविन्द गोविन्द राधे ॥",
                  mantraId: "radhe_radhe",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMantraCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon,
    required String fullText,
    required String mantraId
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            final newMantra = Mantra(
              id: mantraId,
              title: title,
              fullText: fullText,
            );
            final provider = Provider.of<ChantingProvider>(context, listen: false);
            provider.setMantra(newMantra);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChantingScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.deepOrange, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
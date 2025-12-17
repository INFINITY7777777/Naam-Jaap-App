// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chanting_provider.dart';

class ChantingScreen extends StatelessWidget {
  const ChantingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chantingProvider = Provider.of<ChantingProvider>(context);
    final mantra = chantingProvider.currentMantra;

    // Safety check if mantra is missing
    if (mantra == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: const Center(child: Text("No Mantra Selected")),
      );
    }

    // Get the list of buttons (syllables)
   // NEW LINE:
final buttons = chantingProvider.currentButtons;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF9800), Color(0xFFFFE0B2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- 1. COUNTER ---
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.5), width: 4),
                  boxShadow: [
                     BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("${chantingProvider.chantCount}", 
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Text("/ 108", style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- 2. TEXT DISPLAY AREA ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const Text("CHANT THIS MANTRA:", 
                          style: TextStyle(fontSize: 12, letterSpacing: 1.5, color: Colors.grey)),
                        const SizedBox(height: 10),
                        
                        // Target Text (Gray)
                        Text(
                          mantra.fullText,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18, color: Colors.grey[400]),
                        ),
                        const Divider(height: 30),
                        
                        // User Typed Text (Orange & Big)
                        Text(
                          chantingProvider.typedCharacters.isEmpty 
                            ? "Tap buttons below..." 
                            : chantingProvider.displayString, // USES NEW LOGIC
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28, 
                            color: Colors.deepOrange, 
                            fontWeight: FontWeight.bold,
                            height: 1.3
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              
              const Text("Tap the next Akshar:", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),

              // --- 3. SCROLLABLE BUTTONS AREA ---
              Expanded(
                flex: 1, // Takes remaining space
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8.0, // Horizontal gap
                      runSpacing: 8.0, // Vertical gap
                      children: buttons.map((syllable) {
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              chantingProvider.inputCharacter(syllable);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.orange.shade100),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2, offset: const Offset(0, 2))
                                ]
                              ),
                              // Smaller Font for Buttons
                              child: Text(
                                syllable, 
                                style: const TextStyle(
                                  fontSize: 18, 
                                  fontWeight: FontWeight.bold, 
                                  color: Colors.deepOrange
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
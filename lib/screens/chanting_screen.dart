// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import '../providers/chanting_provider.dart';
import 'package:int_project/database_service.dart';

class ChantingScreen extends StatefulWidget {
  const ChantingScreen({super.key});

  @override
  State<ChantingScreen> createState() => _ChantingScreenState();
}

class _ChantingScreenState extends State<ChantingScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    // Initialize confetti for celebration
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChantingProvider>(
      builder: (context, provider, child) {
        // Safe check: If no mantra is selected, show loader
        if (provider.currentMantra == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Scaffold(
              backgroundColor: Colors.orange.shade50,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Count: ${provider.count} / 108",
                  style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
              ),
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Column(
                  children: [
                    // 1. PROGRESS BAR
                    LinearProgressIndicator(
                      value: provider.count / 108,
                      backgroundColor: Colors.orange.shade100,
                      color: Colors.deepOrange,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 20),

                    // --- 2. FULL MANTRA DISPLAY (Reference) ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.withOpacity(0.5)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Chant this Mantra:",
                            style: TextStyle(color: Colors.deepOrange, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.currentMantra?.fullText ?? "",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20, 
                              color: Colors.black87, 
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    // --- 3. TYPING AREA + BACKSPACE ---
                    Expanded(
                      flex: 2,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(color: 
                            Colors.black.withOpacity(0.05), blurRadius: 10)
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Form the Mantra below:", style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 10),
                            
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // The Text You Are Forming
                                Flexible(
                                  child: Text(
                                    provider.displayString.isEmpty ? "..." : provider.displayString,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                
                                // Backspace Button (Only visible when typing)
                                if (provider.displayString.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: IconButton(
                                      icon: const Icon(Icons.backspace_outlined, color: Colors.redAccent),
                                      onPressed: () {
                                        provider.backspace();
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- 4. KEYBOARD BUTTONS (Unique Words) ---
                    if (provider.count < 108)
                      Expanded(
                        flex: 3, 
                        child: SingleChildScrollView(
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: provider.currentButtons.map((word) {
                              return ElevatedButton(
                                onPressed: () {
                                  // A. Send Input
                                  provider.inputCharacter(word);

                                  // B. Check for 108 Completion
                                  if (provider.count == 108) {
                                    _confettiController.play();
                                    _showCompletionDialog(context, provider);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Text(
                                  word,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(bottom: 50.0),
                        child: Text(
                          "Sadhana Complete 🙏",
                          style: TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // --- 5. CONFETTI OVERLAY ---
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2, // Down
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.3,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange],
            ),
          ],
        );
      },
    );
  }

  void _showCompletionDialog(BuildContext screenContext, ChantingProvider provider) {
    showDialog(
      context: screenContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 10),
            Text("Sadhana Complete!", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          "You have successfully completed 108 mantras.\nMay this bring you peace.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // 1. Close the popup dialog immediately
              Navigator.of(dialogContext).pop();

              try {
                // 2. Reset the counter
                provider.reset();

                // 3. Attempt to save to database
                await DatabaseService().updateProgress(
                  mantrasToAdd: 108, 
                  minutesToAdd: 10
                );
              } catch (e) {
                print("Error saving data: $e");
              } finally { 
                // <--- FIXED: Used 'finally' instead of 'final'
                
                // 4. Force Redirect to Home (Runs no matter what)
                if (screenContext.mounted) {
                  Navigator.of(screenContext).pop();
                }
              }
            },
            child: const Text("Finish", style: TextStyle(color: Colors.deepOrange)),
          )
        ],
      ),
    );
  }
}
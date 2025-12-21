import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import '../models/mantra.dart';

class ChantingProvider with ChangeNotifier {
  Mantra? _currentMantra;
  List<String> _typedCharacters = [];
  
  // --- DEVELOPER CHEAT: Keep this at 107 to test the confetti quickly ---
  // Change to 0 for the real app.
  int _chantCount = 0; 
  
  List<String> _shuffledButtons = [];

  Mantra? get currentMantra => _currentMantra;
  List<String> get typedCharacters => _typedCharacters;

  // --- 1. COMPATIBILITY FIX ---
  // The UI we built earlier looks for "count", so we add this alias.
  int get count => _chantCount; 
  int get chantCount => _chantCount; // Keep your original getter too

  List<String> get currentButtons {
    if (_shuffledButtons.isEmpty && _currentMantra != null) {
      _generateButtons(shuffle: true);
    }
    return _shuffledButtons;
  }

  String get displayString {
    if (_currentMantra == null) return "";
    
    String rawInput = _typedCharacters.join();
    String fullTarget = _currentMantra!.fullText;
    
    StringBuffer buffer = StringBuffer();
    int inputIdx = 0;

    for (int i = 0; i < fullTarget.length; i++) {
      if (inputIdx >= rawInput.length) break;

      if (fullTarget[i] == ' ' || fullTarget[i] == '\n') {
        buffer.write(' '); 
      } else {
        buffer.write(rawInput[inputIdx]);
        inputIdx++;
      }
    }
    return buffer.toString();
  }

  void setMantra(Mantra mantra) {
    _currentMantra = mantra;
    _typedCharacters = [];
    _chantCount = 0; // --- CHEAT: Start at 107 to test ---
    _generateButtons(shuffle: true);
    notifyListeners();
  }

  // --- 2. RESET FUNCTION ---
  // Added this so the "Finish" button in the popup works
  void reset() {
    _chantCount = 0;
    _typedCharacters = [];
    _generateButtons(shuffle: true);
    notifyListeners();
  }

  void inputCharacter(String input) {
    if (_currentMantra == null) return;
    
    // If we already hit 108, stop accepting inputs
    if (_chantCount >= 108) return; 

    String cleanTarget = _currentMantra!.fullText.replaceAll(RegExp(r'\s+'), '');
    String currentInput = _typedCharacters.join();
    String proposedInput = currentInput + input;

    // Check if the input matches the start of the mantra
    if (cleanTarget.startsWith(proposedInput)) {
      _typedCharacters.add(input);
      HapticFeedback.lightImpact(); 
      
      // Check for Completion of one full Mantra
      if (proposedInput.length == cleanTarget.length) {
        _chantCount++;
        _typedCharacters = []; 
        
        HapticFeedback.mediumImpact(); 
        
        // --- 3. STOP AT 108 ---
        // Only shuffle for the NEXT round if we haven't reached 108 yet.
        if (_chantCount < 108) {
           _generateButtons(shuffle: true);
        } else {
           // We hit 108! 
           // We do NOT generate new buttons.
           // This leaves the screen static so the Confetti can play.
           _shuffledButtons = []; // Clear buttons to make screen clean (optional)
        }
      }
      notifyListeners();
    } else {
       HapticFeedback.heavyImpact();
    }
  }

  void _generateButtons({bool shuffle = false}) {
    if (_currentMantra == null) return;

    List<String> buttons = _currentMantra!.fullText.split(' ').where((s) => s.isNotEmpty).toList();

    if (shuffle) {
      buttons.shuffle();
    }

    _shuffledButtons = buttons;
  }
}
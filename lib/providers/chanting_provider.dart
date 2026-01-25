import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
// import 'dart:math'; // Required for shuffling
import '../models/mantra.dart';

class ChantingProvider with ChangeNotifier {
  Mantra? _currentMantra;
  
 

  // We now track a list of WORDS, not just characters
  List<String> _userSequence = []; 
  
  // The correct full sequence of words for the current mantra
  List<String> _targetSequence = [];

  // The unique buttons to display (The "Keyboard")
  List<String> _uniqueButtons = [];

  int _chantCount = 0; 

  Mantra? get currentMantra => _currentMantra;
  
  // Compatibility getters
  int get count => _chantCount; 
  int get chantCount => _chantCount; 

  // Return the unique list of buttons (Keyboard)
  List<String> get currentButtons => _uniqueButtons;

  // Display the sentence formed so far by joining words with spaces
  String get displayString => _userSequence.join(" ");

  void setMantra(Mantra mantra) {
    _currentMantra = mantra;
    _chantCount = 0;
    
    // 1. Split full text into words
    _targetSequence = mantra.fullText.split(' ').where((w) => w.isNotEmpty).toList();
    
    // 2. Create Unique Buttons and Shuffle IMMEDIATELY
    _uniqueButtons = _targetSequence.toSet().toList()..shuffle();
    
    _userSequence = []; 
    notifyListeners();
  }

  void reset() {
  _chantCount = 0; // or whatever your variable is named
  // clear any other variables if needed, e.g., currentWord = ""
  notifyListeners();
}

  void inputCharacter(String word) {
    if (_currentMantra == null) return;
    if (_chantCount >= 108) return; 

    // 1. Add the clicked word to the sequence
    _userSequence.add(word);

    // 2. Validate: Is the sentence correct so far?
    String formedSentence = _userSequence.join(" ");
    
    String expectedSentence = "";
    if (_userSequence.length <= _targetSequence.length) {
      expectedSentence = _targetSequence.sublist(0, _userSequence.length).join(" ");
    }

    if (formedSentence == expectedSentence) {
      // --- CORRECT WORD ---
      HapticFeedback.lightImpact();

      // 3. Check for Full Completion of the Mantra
      if (_userSequence.length == _targetSequence.length) {
        _chantCount++;
        _userSequence = []; // Clear the text for the next round
        HapticFeedback.mediumImpact();
        
        // --- NEW CHANGE: SHUFFLE EVERY TIME ---
        // As long as we haven't reached 108, shuffle the buttons
        if (_chantCount < 108) {
          _uniqueButtons.shuffle();
        }
      }
    } else {
      // --- WRONG WORD ---
      HapticFeedback.heavyImpact();
      _userSequence.removeLast(); // Auto-remove wrong word
    }
    
    notifyListeners();
  }

  void backspace() {
    if (_userSequence.isNotEmpty) {
      _userSequence.removeLast();
      notifyListeners();
    }
  }
}
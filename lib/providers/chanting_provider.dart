import 'package:flutter/material.dart';
import '../models/mantra.dart';

class ChantingProvider with ChangeNotifier {
  Mantra? _currentMantra;
  List<String> _typedCharacters = [];
  int _chantCount = 0;
  List<String> _shuffledButtons = [];

  Mantra? get currentMantra => _currentMantra;
  List<String> get typedCharacters => _typedCharacters;
  int get chantCount => _chantCount;

  // --- FIX IS HERE: Auto-generate buttons if the list is empty ---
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
    _chantCount = 0; 
    _generateButtons(shuffle: true); // Initial shuffle
    notifyListeners();
  }

  void inputCharacter(String input) {
    if (_currentMantra == null) return;

    String cleanTarget = _currentMantra!.fullText.replaceAll(RegExp(r'\s+'), '');
    String currentInput = _typedCharacters.join();
    String proposedInput = currentInput + input;

    if (cleanTarget.startsWith(proposedInput)) {
      _typedCharacters.add(input);
      
      // Check for Completion
      if (proposedInput.length == cleanTarget.length) {
        _chantCount++;
        _typedCharacters = []; 
        
        // Shuffle buttons for the next round!
        _generateButtons(shuffle: true);
      }
      notifyListeners();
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
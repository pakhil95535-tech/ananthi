import 'package:flutter/material.dart';
import '../../data/models/text_model.dart';
import '../../../../core/network/api_service.dart';

class TextProvider with ChangeNotifier {
  List<TextModel> _texts = [];
  bool _isLoading = false;

  List<TextModel> get texts => _texts;
  bool get isLoading => _isLoading;

  Future<void> createText({
    required String content,
    required String backgroundColor,
    required String textColor,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.createText(
        content: content,
        backgroundColor: backgroundColor,
        textColor: textColor,
      );
      await fetchTexts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTexts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.instance.getAllTexts();
      _texts = (data).map((item) => TextModel.fromJson(item)).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteText(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.deleteText(id);
      _texts.removeWhere((text) => text.id == id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

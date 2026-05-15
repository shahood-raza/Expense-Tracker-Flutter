import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/expense.dart';
import '../models/category.dart';
import '../models/tag.dart';

class ExpenseProvider with ChangeNotifier {
  final storage = const FlutterSecureStorage();
  final String apiBase = "https://expense-tracker-backend-black-beta.vercel.app/api";

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String _errorMessage = "";

  // Categories with defaults
  final List<ExpenseCategory> _categories = [
    ExpenseCategory(id: '1', name: 'Food', isDefault: true),
    ExpenseCategory(id: '2', name: 'Transport', isDefault: true),
    ExpenseCategory(id: '3', name: 'Entertainment', isDefault: true),
    ExpenseCategory(id: '4', name: 'Office', isDefault: true),
    ExpenseCategory(id: '5', name: 'Gym', isDefault: true),
    ExpenseCategory(id: '6', name: 'Other', isDefault: true),
  ];

  // Tags with defaults
  final List<Tag> _tags = [
    Tag(id: '1', name: 'Breakfast'),
    Tag(id: '2', name: 'Lunch'),
    Tag(id: '3', name: 'Dinner'),
  ];

  List<Expense> get expenses => _expenses;
  List<ExpenseCategory> get categories => _categories;
  List<Tag> get tags => _tags;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  ExpenseProvider() {
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    await fetchExpenses();
    await fetchCategories();
    await fetchTags();
  }

  // --- EXPENSES API ---
  Future<void> fetchExpenses() async {
    _isLoading = true;
    _errorMessage = "";
    notifyListeners();

    String? token = await storage.read(key: 'token');
    try {
      final response = await http.get(
        Uri.parse("$apiBase/expenses"), 
        headers: {'x-auth-token': token ?? ''}
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _expenses = data.map((item) {
          var json = Map<String, dynamic>.from(item);
          json['id'] = json['_id'].toString();
          return Expense.fromJson(json);
        }).toList();
        _errorMessage = "";
      } else {
        _errorMessage = "Server Error: ${response.statusCode}";
      }
    } catch (e) {
      _errorMessage = "Unable to connect to the server or internet connection issue. Please try again later.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(Expense expense) async {
    String? token = await storage.read(key: 'token');
    try {
      final response = await http.post(
        Uri.parse("$apiBase/expenses"),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token ?? ''},
        body: jsonEncode({
          'amount': expense.amount,
          'categoryId': expense.categoryId,
          'payee': expense.payee,
          'note': expense.note,
          'date': expense.date.toIso8601String(),
          'tag': expense.tag,
        }),
      );
      if (response.statusCode == 200) fetchExpenses();
    } catch (e) {
      print("Add Expense Error: $e");
    }
  }

  Future<void> removeExpense(String id) async {
    String? token = await storage.read(key: 'token');
    try {
      await http.delete(Uri.parse("$apiBase/expenses/$id"), headers: {'x-auth-token': token ?? ''});
      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      print("Delete Expense Error: $e");
    }
  }

  // --- CATEGORIES API ---
  Future<void> fetchCategories() async {
    String? token = await storage.read(key: 'token');
    try {
      final response = await http.get(Uri.parse("$apiBase/categories"), headers: {'x-auth-token': token ?? ''});
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _categories.removeWhere((cat) => !cat.isDefault);
        for (var item in data) {
          var json = Map<String, dynamic>.from(item);
          json['id'] = json['_id'].toString();
          _categories.add(ExpenseCategory.fromJson(json));
        }
        notifyListeners();
      }
    } catch (e) { print(e); }
  }

  Future<void> addCategory(ExpenseCategory category) async {
    String? token = await storage.read(key: 'token');
    try {
      final response = await http.post(Uri.parse("$apiBase/categories"), headers: {'Content-Type': 'application/json', 'x-auth-token': token ?? ''}, body: jsonEncode({'name': category.name}));
      if (response.statusCode == 200) fetchCategories();
    } catch (e) { print(e); }
  }

  Future<void> removeCategory(String id) async {
    String? token = await storage.read(key: 'token');
    try {
      if (id.length > 5) { // MongoDB ID check
        await http.delete(Uri.parse("$apiBase/categories/$id"), headers: {'x-auth-token': token ?? ''});
      }
      _categories.removeWhere((cat) => cat.id == id);
      notifyListeners();
    } catch (e) { print(e); }
  }

  // --- TAGS API ---
  Future<void> fetchTags() async {
    String? token = await storage.read(key: 'token');
    try {
      final response = await http.get(Uri.parse("$apiBase/tags"), headers: {'x-auth-token': token ?? ''});
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _tags.removeWhere((tag) => tag.id.length > 5);
        for (var item in data) {
          var json = Map<String, dynamic>.from(item);
          json['id'] = json['_id'].toString();
          _tags.add(Tag.fromJson(json));
        }
        notifyListeners();
      }
    } catch (e) { print(e); }
  }

  Future<void> addTag(Tag tag) async {
    String? token = await storage.read(key: 'token');
    try {
      final response = await http.post(Uri.parse("$apiBase/tags"), headers: {'Content-Type': 'application/json', 'x-auth-token': token ?? ''}, body: jsonEncode({'name': tag.name}));
      if (response.statusCode == 200) fetchTags();
    } catch (e) { print(e); }
  }

  Future<void> removeTag(String id) async {
    String? token = await storage.read(key: 'token');
    try {
      if (id.length > 5) { // MongoDB ID check
        await http.delete(Uri.parse("$apiBase/tags/$id"), headers: {'x-auth-token': token ?? ''});
      }
      _tags.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) { print(e); }
  }
}
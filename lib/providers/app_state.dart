import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Message {
  final String id;
  final String role;
  final String text;
  final DateTime timestamp;
  final Map<String, dynamic>? action;
  final Map<String, dynamic>? data;

  Message({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.action,
    this.data,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'text': text,
    'timestamp': timestamp.toIso8601String(),
    'action': action,
    'data': data,
  };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'] as String,
    role: json['role'] as String,
    text: json['text'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    action: json['action'] as Map<String, dynamic>?,
    data: json['data'] as Map<String, dynamic>?,
  );
}

class Service {
  final String id;
  final String name;
  final String price;
  final String duration;

  Service({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'duration': duration,
  };

  factory Service.fromJson(Map<String, dynamic> json) => Service(
    id: json['id'] as String,
    name: json['name'] as String,
    price: json['price'] as String,
    duration: json['duration'] as String,
  );
}

class Reservation {
  final String id;
  final String customer;
  final String service;
  final String date;
  final String status;

  Reservation({
    required this.id,
    required this.customer,
    required this.service,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer': customer,
    'service': service,
    'date': date,
    'status': status,
  };

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
    id: json['id'] as String,
    customer: json['customer'] as String,
    service: json['service'] as String,
    date: json['date'] as String,
    status: json['status'] as String,
  );
}

class AppState extends ChangeNotifier {
  List<Message> _messages = [];
  List<Service> _services = [];
  List<Reservation> _reservations = [];
  String? _userId;
  String? _userEmail;
  bool _isOnline = true;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Message> get messages => _messages;
  List<Service> get services => _services;
  List<Reservation> get reservations => _reservations;
  String? get userId => _userId;
  String? get userEmail => _userEmail;
  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AppState() {
    _initializeFromStorage();
  }

  Future<void> _initializeFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load messages
    final messagesJson = prefs.getStringList('messages') ?? [];
    _messages = messagesJson
        .map((m) => Message.fromJson(jsonDecode(m)))
        .toList();

    // Load services
    final servicesJson = prefs.getStringList('services') ?? [];
    _services = servicesJson
        .map((s) => Service.fromJson(jsonDecode(s)))
        .toList();

    // Load reservations
    final reservationsJson = prefs.getStringList('reservations') ?? [];
    _reservations = reservationsJson
        .map((r) => Reservation.fromJson(jsonDecode(r)))
        .toList();

    // Load user info
    _userId = prefs.getString('userId');
    _userEmail = prefs.getString('userEmail');

    notifyListeners();
  }

  Future<void> addMessage(Message message) async {
    _messages.add(message);
    await _saveMessages();
    notifyListeners();
  }

  Future<void> addService(Service service) async {
    _services.add(service);
    await _saveServices();
    notifyListeners();
  }

  Future<void> addReservation(Reservation reservation) async {
    _reservations.add(reservation);
    await _saveReservations();
    notifyListeners();
  }

  Future<void> setUser(String id, String email) async {
    _userId = id;
    _userEmail = email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', id);
    await prefs.setString('userEmail', email);
    notifyListeners();
  }

  void setOnlineStatus(bool isOnline) {
    _isOnline = isOnline;
    notifyListeners();
  }

  void setLoading(bool isLoading) {
    _isLoading = isLoading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _messages.clear();
    _services.clear();
    _reservations.clear();
    _userId = null;
    _userEmail = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = _messages.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList('messages', messagesJson);
  }

  Future<void> _saveServices() async {
    final prefs = await SharedPreferences.getInstance();
    final servicesJson = _services.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList('services', servicesJson);
  }

  Future<void> _saveReservations() async {
    final prefs = await SharedPreferences.getInstance();
    final reservationsJson = _reservations.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList('reservations', reservationsJson);
  }
}

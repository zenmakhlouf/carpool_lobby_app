import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class FirebaseService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();

  UserModel? _currentUser;
  List<UserModel> _lobbyUsers = [];

  UserModel? get currentUser => _currentUser;
  List<UserModel> get lobbyUsers => _lobbyUsers;

  Stream<List<UserModel>> get lobbyStream {
    return _firestore
        .collection('lobby')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<void> signInAnonymously(String name, UserRole role) async {
    try {
      UserCredential result = await _auth.signInAnonymously();
      _currentUser = UserModel(id: result.user!.uid, name: name, role: role);

      await _firestore
          .collection('lobby')
          .doc(_currentUser!.id)
          .set(_currentUser!.toJson());

      _listenToLobbyChanges();
      notifyListeners();
    } catch (e) {
      print('Error signing in: $e');
    }
  }

  void _listenToLobbyChanges() {
    _firestore.collection('lobby').snapshots().listen((snapshot) {
      _lobbyUsers = snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();

      // Send notifications for status changes
      for (var user in _lobbyUsers) {
        if (user.id != _currentUser?.id) {
          _checkForNotifications(user);
        }
      }

      notifyListeners();
    });
  }

  void _checkForNotifications(UserModel user) {
    switch (user.status) {
      case UserStatus.ready:
        _notificationService.showNotification(
          '${user.name} is ready!',
          '${user.name} has marked themselves as ready',
        );
        break;
      case UserStatus.onTheWay:
        if (user.role == UserRole.driver) {
          _notificationService.showNotification(
            'Driver on the way!',
            '${user.name} has left home and is coming to pick you up',
          );
        } else {
          _notificationService.showNotification(
            '${user.name} is on the way',
            '${user.name} is heading to the pickup zone',
          );
        }
        break;
      case UserStatus.arrived:
        _notificationService.showNotification(
          '${user.name} has arrived!',
          '${user.name} is at the pickup zone',
        );
        break;
      default:
        break;
    }
  }

  Future<void> updateStatus(UserStatus newStatus) async {
    if (_currentUser != null) {
      _currentUser!.status = newStatus;
      _currentUser!.lastUpdated = DateTime.now();

      await _firestore
          .collection('lobby')
          .doc(_currentUser!.id)
          .update(_currentUser!.toJson());

      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_currentUser != null) {
      await _firestore.collection('lobby').doc(_currentUser!.id).delete();
    }
    await _auth.signOut();
    _currentUser = null;
    _lobbyUsers.clear();
    notifyListeners();
  }
}

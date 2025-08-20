import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class LobbyScreen extends StatefulWidget {
  @override
  _LobbyScreenState createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Consumer<FirebaseService>(
            builder: (context, firebaseService, child) {
              return StreamBuilder<List<UserModel>>(
                stream: firebaseService.lobbyStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  List<UserModel> users = snapshot.data!;
                  UserModel? driver = users.firstWhere(
                    (user) => user.role == UserRole.driver,
                    orElse: () =>
                        UserModel(id: '', name: '', role: UserRole.driver),
                  );
                  List<UserModel> passengers = users
                      .where((user) => user.role == UserRole.passenger)
                      .toList();

                  return Column(
                    children: [
                      _buildHeader(firebaseService),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _buildLobbyStatus(users),
                              SizedBox(height: 30),
                              _buildDriverSection(driver),
                              SizedBox(height: 20),
                              _buildPassengersSection(passengers),
                              Spacer(),
                              _buildActionButtons(firebaseService),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(FirebaseService firebaseService) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(color: Colors.cyanAccent.withOpacity(0.5)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RIDE LOBBY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                firebaseService.currentUser?.name ?? '',
                style: TextStyle(color: Colors.cyanAccent, fontSize: 16),
              ),
            ],
          ),
          IconButton(
            onPressed: () => firebaseService.signOut(),
            icon: Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildLobbyStatus(List<UserModel> users) {
    int readyCount = users.where((u) => u.status == UserStatus.ready).length;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white.withOpacity(0.1),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem('ONLINE', '${users.length}', Colors.green),
          _buildStatusItem('READY', '$readyCount', Colors.orange),
          _buildStatusItem(
            'IN GAME',
            '${users.where((u) => u.status == UserStatus.inCar).length}',
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildDriverSection(UserModel? driver) {
    if (driver?.id.isEmpty ?? true) {
      return Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.red.withOpacity(0.2),
          border: Border.all(color: Colors.red.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 10),
            Text(
              'No driver in lobby',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return _buildPlayerCard(driver!, isDriver: true);
  }

  Widget _buildPassengersSection(List<UserModel> passengers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PASSENGERS (${passengers.length})',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: 15),
        ...passengers.map(
          (passenger) => Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _buildPlayerCard(passenger),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCard(UserModel user, {bool isDriver = false}) {
    Color statusColor = _getStatusColor(user.status);
    String statusText = _getStatusText(user.status);

    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: isDriver
            ? Colors.orange.withOpacity(0.2)
            : Colors.blue.withOpacity(0.2),
        border: Border.all(
          color: isDriver ? Colors.orange : Colors.blue,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              isDriver ? Icons.drive_eta : Icons.person,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _buildStatusIndicator(user.status),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(UserStatus status) {
    if (status == UserStatus.ready || status == UserStatus.onTheWay) {
      return AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getStatusColor(status),
              ),
            ),
          );
        },
      );
    }
    return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getStatusColor(status),
      ),
    );
  }

  Widget _buildActionButtons(FirebaseService firebaseService) {
    UserModel? currentUser = firebaseService.currentUser;
    if (currentUser == null) return SizedBox();

    return Column(
      children: [
        if (currentUser.role == UserRole.driver) ...[
          _buildActionButton(
            'READY TO GO',
            Colors.green,
            Icons.check_circle,
            () => firebaseService.updateStatus(UserStatus.ready),
            enabled: currentUser.status == UserStatus.waiting,
          ),
          SizedBox(height: 15),
          _buildActionButton(
            'LEAVING HOME',
            Colors.orange,
            Icons.directions_car,
            () => firebaseService.updateStatus(UserStatus.onTheWay),
            enabled: currentUser.status == UserStatus.ready,
          ),
          SizedBox(height: 15),
          _buildActionButton(
            'ARRIVED AT PICKUP',
            Colors.purple,
            Icons.location_on,
            () => firebaseService.updateStatus(UserStatus.arrived),
            enabled: currentUser.status == UserStatus.onTheWay,
          ),
        ] else ...[
          _buildActionButton(
            'READY',
            Colors.green,
            Icons.check_circle,
            () => firebaseService.updateStatus(UserStatus.ready),
            enabled: currentUser.status == UserStatus.waiting,
          ),
          SizedBox(height: 15),
          _buildActionButton(
            'ON MY WAY',
            Colors.orange,
            Icons.directions_walk,
            () => firebaseService.updateStatus(UserStatus.onTheWay),
            enabled: currentUser.status == UserStatus.ready,
          ),
          SizedBox(height: 15),
          _buildActionButton(
            'AT PICKUP ZONE',
            Colors.purple,
            Icons.location_on,
            () => firebaseService.updateStatus(UserStatus.arrived),
            enabled: currentUser.status == UserStatus.onTheWay,
          ),
        ],
        SizedBox(height: 15),
        _buildActionButton(
          'RESET STATUS',
          Colors.grey,
          Icons.refresh,
          () => firebaseService.updateStatus(UserStatus.waiting),
          enabled: true,
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String text,
    Color color,
    IconData icon,
    VoidCallback onPressed, {
    required bool enabled,
  }) {
    return Container(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon, size: 24),
        label: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? color : Colors.grey,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: enabled ? 8 : 0,
          shadowColor: color.withOpacity(0.5),
        ),
      ),
    );
  }

  Color _getStatusColor(UserStatus status) {
    switch (status) {
      case UserStatus.waiting:
        return Colors.grey;
      case UserStatus.ready:
        return Colors.green;
      case UserStatus.onTheWay:
        return Colors.orange;
      case UserStatus.arrived:
        return Colors.purple;
      case UserStatus.inCar:
        return Colors.blue;
    }
  }

  String _getStatusText(UserStatus status) {
    switch (status) {
      case UserStatus.waiting:
        return 'Waiting...';
      case UserStatus.ready:
        return 'READY!';
      case UserStatus.onTheWay:
        return 'On the way';
      case UserStatus.arrived:
        return 'ARRIVED';
      case UserStatus.inCar:
        return 'In car';
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
}

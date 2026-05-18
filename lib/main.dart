import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Location',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFF0A1628)),
      home: const LocationScreen(),
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  Position? _position;
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedNav = 0;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() { _errorMessage = 'Location services are disabled.'; _isLoading = false; });
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() { _errorMessage = 'Location permission denied.'; _isLoading = false; });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() { _errorMessage = 'Permission permanently denied. Enable in settings.'; _isLoading = false; });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() { _position = pos; _isLoading = false; });
    } catch (e) {
      setState(() { _errorMessage = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00BCD4),
        leading: const Icon(Icons.arrow_back, color: Colors.white),
        title: const Text('My Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        centerTitle: true,
        actions: const [Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.more_vert, color: Colors.white))],
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4)))
          : _errorMessage != null
          ? _buildError()
          : _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          // GPS Active tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF162035),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1E3A5F), width: 0.5),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Color(0xFF00BCD4), size: 10),
                SizedBox(width: 6),
                Text('GPS Active', style: TextStyle(color: Color(0xFF00BCD4), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Pin Icon
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF162035),
              border: Border.all(color: const Color(0xFF1E3A5F), width: 1.5),
            ),
            child: const Icon(Icons.location_on, color: Color(0xFF00BCD4), size: 48),
          ),
          const SizedBox(height: 24),

          // Mini map
          Container(
            height: 110, width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF162035),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E3A5F), width: 0.5),
            ),
            child: const Center(
              child: Icon(Icons.map_outlined, color: Color(0xFF1E3A5F), size: 40),
            ),
          ),
          const SizedBox(height: 14),

          // Latitude card
          _coordCard(
            icon: Icons.arrow_upward,
            label: 'Latitude',
            value: _position != null
                ? _position!.latitude.toStringAsFixed(4) + '°'
                : 'N/A',
            direction: 'North',
          ),
          const SizedBox(height: 12),

          // Longitude card
          _coordCard(
            icon: Icons.arrow_forward,
            label: 'Longitude',
            value: _position != null
                ? _position!.longitude.toStringAsFixed(4) + '°'
                : 'N/A',
            direction: 'East',
          ),
          const SizedBox(height: 16),

          // Refresh button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _determinePosition,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coordCard({required IconData icon, required String label, required String value, required String direction}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111F35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E3A5F), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFF00BCD4), size: 14),
            const SizedBox(width: 6),
            Text(label.toUpperCase(), style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, letterSpacing: 1)),
          ]),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w500)),
          Text(direction, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          const SizedBox(height: 8),
          Row(children: [
            Container(width: 7, height: 7, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF22C55E))),
            const SizedBox(width: 6),
            const Text('±3m accuracy', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          ]),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, color: Colors.redAccent, size: 64),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 15), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _determinePosition,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF111827),
      selectedItemColor: const Color(0xFF00BCD4),
      unselectedItemColor: const Color(0xFF4B5563),
      currentIndex: _selectedNav,
      onTap: (i) => setState(() => _selectedNav = i),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Location'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }
}
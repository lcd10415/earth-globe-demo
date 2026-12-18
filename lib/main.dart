import 'package:flutter/material.dart';
import 'package:flutter_earth_globe/flutter_earth_globe.dart';
import 'package:flutter_earth_globe/flutter_earth_globe_controller.dart';
import 'package:flutter_earth_globe/globe_coordinates.dart';
import 'package:flutter_earth_globe/point.dart';
import 'package:flutter_earth_globe/point_connection.dart';
import 'package:flutter_earth_globe/point_connection_style.dart';

void main() {
  runApp(const EarthGlobeDemoApp());
}

class EarthGlobeDemoApp extends StatelessWidget {
  const EarthGlobeDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Earth Globe Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF1B6CA8),
        useMaterial3: true,
      ),
      home: const GlobeHomePage(),
    );
  }
}

class _City {
  const _City(this.name, this.lat, this.lon, this.color);
  final String name;
  final double lat;
  final double lon;
  final Color color;
}

class GlobeHomePage extends StatefulWidget {
  const GlobeHomePage({super.key});

  @override
  State<GlobeHomePage> createState() => _GlobeHomePageState();
}

class _GlobeHomePageState extends State<GlobeHomePage> {
  late final FlutterEarthGlobeController _controller;
  String? _selected;
  String? _hover;

  static const _cities = <_City>[
    _City('北京', 39.9042, 116.4074, Color(0xFFE53935)),
    _City('上海', 31.2304, 121.4737, Color(0xFFFFB300)),
    _City('深圳', 22.5431, 114.0579, Color(0xFF43A047)),
    _City('东京', 35.6762, 139.6503, Color(0xFF1E88E5)),
    _City('新加坡', 1.3521, 103.8198, Color(0xFF8E24AA)),
    _City('伦敦', 51.5074, -0.1278, Color(0xFF00ACC1)),
    _City('纽约', 40.7128, -74.0060, Color(0xFFFB8C00)),
    _City('悉尼', -33.8688, 151.2093, Color(0xFF5E35B1)),
  ];

  @override
  void initState() {
    super.initState();
    _controller = FlutterEarthGlobeController(
      rotationSpeed: 0.04,
      isRotating: true,
      isBackgroundFollowingSphereRotation: true,
      isDayNightCycleEnabled: true,
      background: Image.asset('assets/2k_stars.jpg').image,
      surface: Image.asset('assets/2k_earth-day.jpg').image,
      nightSurface: Image.asset('assets/2k_earth-night.jpg').image,
    );

    for (final city in _cities) {
      _controller.addPoint(
        Point(
          id: city.name,
          coordinates: GlobeCoordinates(city.lat, city.lon),
          label: city.name,
          isLabelVisible: true,
          style: PointStyle(color: city.color, size: 7),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              setState(() => _selected = city.name);
            });
          },
          onHover: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (_hover == city.name) return;
              setState(() => _hover = city.name);
            });
          },
        ),
      );
    }

    // Demo arcs: Beijing → London, Shanghai → New York, Shenzhen → Singapore
    _addConnection('北京', '伦敦');
    _addConnection('上海', '纽约');
    _addConnection('深圳', '新加坡');

  }

  void _addConnection(String from, String to) {
    final a = _cities.firstWhere((c) => c.name == from);
    final b = _cities.firstWhere((c) => c.name == to);
    _controller.addPointConnection(
      PointConnection(
        id: '$from-$to',
        start: GlobeCoordinates(a.lat, a.lon),
        end: GlobeCoordinates(b.lat, b.lon),
        label: '$from → $to',
        isLabelVisible: false,
        style: const PointConnectionStyle(
          type: PointConnectionType.dashed,
          color: Color(0xAA64B5F6),
          lineWidth: 1.5,
          dashAnimateTime: 2500,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _focusCity(_City city) {
    setState(() => _selected = city.name);
    _controller.focusOnCoordinates(
      GlobeCoordinates(city.lat, city.lon),
      animate: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final radius = (size.shortestSide * 0.32).clamp(110.0, 220.0);

    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterEarthGlobe(
              controller: _controller,
              radius: radius,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '3D Earth Globe Demo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '基于 flutter_earth_globe · 经纬度与真实地理对齐',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  if (_selected != null || _hover != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _selected != null
                            ? '已选：$_selected'
                            : '悬停：$_hover',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final city in _cities)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: CircleAvatar(
                                backgroundColor: city.color,
                                radius: 6,
                              ),
                              label: Text(city.name),
                              onPressed: () => _focusCity(city),
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.08,
                              ),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

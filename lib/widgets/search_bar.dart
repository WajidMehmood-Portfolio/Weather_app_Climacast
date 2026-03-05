import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({super.key});

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white, // ✅ Light background for contrast
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(_isFocused ? 0.25 : 0.1),
            blurRadius: _isFocused ? 15 : 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        style: GoogleFonts.poppins(
          color: Colors.black87, // ✅ Dark text for visibility
          fontSize: 14,
        ),
        onTap: () => setState(() => _isFocused = true),
        onSubmitted: (value) {
          if (value.isNotEmpty) {
            Provider.of<WeatherProvider>(context, listen: false)
                .getWeatherForCity(value);
            _controller.clear();
          }
          setState(() => _isFocused = false);
        },
        decoration: InputDecoration(
          hintText: 'Search city...',
          hintStyle: GoogleFonts.poppins(
            color: Colors.grey[500], // ✅ Softer hint color
            fontSize: 14,
          ),
          prefixIcon: const Icon(Icons.search, color: AppColors.primaryBlue),
          suffixIcon: GestureDetector(
            onTap: () {
              Provider.of<WeatherProvider>(context, listen: false)
                  .getWeatherForCurrentLocation();
              setState(() => _isFocused = false);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue, // ✅ Blue accent button
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.my_location,
                color: Colors.white, // ✅ White icon for contrast
                size: 20,
              ),
            ),
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primaryBlue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Appearance Section
              _buildSectionTitle('Appearance'),
              const SizedBox(height: 8),
              _buildThemeTile(weatherProvider),
              
              const SizedBox(height: 24),
              
              // Favorites Section
              _buildSectionTitle('Favorites'),
              const SizedBox(height: 8),
              _buildFavoritesSection(weatherProvider),
              
              const SizedBox(height: 24),
              
              // About Section
              _buildSectionTitle('About'),
              const SizedBox(height: 8),
              _buildAboutSection(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildThemeTile(WeatherProvider provider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: provider.isDarkMode ? AppColors.deepNavy.withOpacity(0.1) : AppColors.warmYellow.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            provider.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny,
            color: provider.isDarkMode ? AppColors.deepNavy : AppColors.warmYellow,
          ),
        ),
        title: Text(
          'Dark Mode',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Switch between light and dark theme',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
        ),
        trailing: Switch(
          value: provider.isDarkMode,
          onChanged: (value) => provider.toggleDarkMode(),
          activeThumbColor: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildFavoritesSection(WeatherProvider provider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.favorite, color: Colors.red),
            title: Text('Favorite Cities'),
            subtitle: Text('Tap to view weather'),
          ),
          if (provider.favoriteCities.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.favorite_border, size: 32, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'No favorites added',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ],
              ),
            )
          else
            ...provider.favoriteCities.map((city) => ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryBlue,
                radius: 14,
                child: Text(
                  city[0].toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(city, style: GoogleFonts.poppins()),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () => provider.removeFromFavorites(city),
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppColors.primaryBlue),
            title: Text('ClimaCast'),
            subtitle: Text('Version 1.0.0'),
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.person_outline, color: Colors.grey),
            title: Text('Developer', style: GoogleFonts.poppins()),
            subtitle: Text('Wajid Mehmood', style: GoogleFonts.poppins()),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined, color: Colors.grey),
            title: Text('Contact', style: GoogleFonts.poppins()),
            subtitle: Text('wajidmehmood074@gmail.com', style: GoogleFonts.poppins(fontSize: 12)),
            onTap: () async {
              final url = Uri.parse('mailto:wajidmehmood074@gmail.com');
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),
        ],
      ),
    );
  }
}
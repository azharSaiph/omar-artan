import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// A city on the flight route, with real coordinates.
class City {
  const City(this.name, this.flag, this.lat, this.lon);

  final String name;
  final String flag;
  final double lat;
  final double lon;
}

const mogadishu = City('MOGADISHU', '🇸🇴', 2.0469, 45.3182);
const istanbul = City('ISTANBUL', '🇹🇷', 41.0082, 28.9784);
const miami = City('MIAMI', '🇺🇸', 25.7617, -80.1918);

/// One chapter of the documentary.
///
/// Image fields are asset paths under assets/images/. Use only images you have
/// a licence for. If a file is missing, the app shows a placeholder instead of crashing.
class FilmScene {
  const FilmScene({
    required this.kicker,
    required this.headline,
    required this.body,
    this.accent = '',
    this.tag,
    this.background,
    this.portrait,
    this.caption,
    this.welcomeImage,
    this.stamp,
    this.disclaimer,
    this.awardTitle,
    this.awardDetail,
    this.footerLine,
    this.route = const [],
  });

  final String kicker;
  final String headline;
  final String accent; // second headline line, drawn in coral
  final String body;
  final String? tag;
  final String? background;
  final String? portrait;
  final String? caption;
  final String? welcomeImage;
  final String? stamp;
  final String? disclaimer;
  final String? awardTitle;
  final String? awardDetail;
  final String? footerLine;
  final List<City> route; // non-empty means this scene shows the globe

  bool get hasVisual =>
      route.isNotEmpty || portrait != null || welcomeImage != null;
}

const List<FilmScene> scenes = [
  // 01 Intro
  FilmScene(
    kicker: 'A Somali story • 2026',
    headline: 'OMAR',
    accent: 'ARTAN.',
    body:
        'One man. One dream. A journey that inspired a nation. The story of Somali referee Omar Abdulkadir Artan.',
    tag: 'SOMALI PRIDE • INTERNATIONAL FOOTBALL',
    background: 'assets/images/intro_bg.jpg',
    portrait: 'assets/images/omar_raised.jpg',
  ),

  // 02 Outbound globe
  FilmScene(
    kicker: 'Chapter 01 • The journey begins',
    headline: 'THE ROAD',
    accent: 'TO THE WORLD.',
    body:
        'From Mogadishu, Omar begins his journey through Istanbul towards Miami, preparing for the biggest opportunity of his refereeing career.',
    route: [mogadishu, istanbul, miami],
  ),

  // 03 Miami
  FilmScene(
    kicker: 'Chapter 02 • Miami, United States',
    headline: 'THE WORLD',
    accent: 'CUP DREAM.',
    body:
        'Omar arrives in Miami, ready to join the FIFA World Cup refereeing team. He had been selected to make history as Somalia\'s first World Cup referee.',
    tag: 'FIFA WORLD CUP 2026',
    background: 'assets/images/miami_bg.jpg',
    caption: 'OMAR ABDULKADIR ARTAN • FIFA REFEREE',
  ),

  // 04 Entry denied
  FilmScene(
    kicker: 'Chapter 03 • An unexpected setback',
    headline: 'ENTRY',
    accent: 'DENIED.',
    body:
        'At Miami International Airport, US authorities denied Omar entry, citing vetting concerns. His World Cup dream was interrupted.',
    stamp: 'ENTRY REFUSED • MIAMI',
    disclaimer:
        'CINEMATIC REENACTMENT — NOT AN ACTUAL AIRPORT PHOTOGRAPH.',
    portrait: 'assets/images/final_bg.jpg',
    caption: 'THE DREAM WAS INTERRUPTED',
  ),

  // 05 Return globe
  FilmScene(
    kicker: 'Chapter 04 • The journey home',
    headline: 'BACK TO',
    accent: 'MOGADISHU.',
    body:
        'After the setback in the United States, Omar returns home. What awaits him is something he will never forget.',
    route: [miami, istanbul, mogadishu],
  ),

  // 06 Welcome
  FilmScene(
    kicker: 'Chapter 05 • 10 June 2026',
    headline: 'WELCOME',
    accent: 'HOME, HERO!',
    body:
        'Somali flags. Cheering supporters. A nation standing behind its son at Aden Adde International Airport.',
    // Change this tag so it matches the real source of your welcome photo.
    tag: 'REAL ASSOCIATED PRESS FOOTAGE',
    welcomeImage: 'assets/images/omar_welcome.jpg',
  ),

  // 07 UEFA
  FilmScene(
    kicker: 'Chapter 06 • European recognition',
    headline: 'UEFA',
    accent: 'SUPER CUP.',
    body:
        'After the World Cup disappointment, UEFA appoints Omar Artan to officiate the prestigious 2026 Super Cup between Paris Saint-Germain and Aston Villa.',
    awardTitle: '12 AUGUST 2026',
    awardDetail: 'PSG vs Aston Villa\nSalzburg, Austria',
    background: 'assets/images/uefa_bg.jpg',
  ),

  // 08 Conference League
  FilmScene(
    kicker: 'Chapter 07 • Making history',
    headline: 'THE WORLD',
    accent: 'RECOGNIZES.',
    body:
        'On 11 December 2026, Omar officiates Thun vs Gent in the UEFA Conference League group phase, becoming the first non-UEFA referee to officiate in that phase of a UEFA club competition.',
    awardTitle: 'UEFA CONFERENCE LEAGUE',
    awardDetail: 'FC Thun vs KAA Gent\n11 December 2026',
    footerLine: 'SOMALIA IS PROUD. 🇸🇴',
    portrait: 'assets/images/omar_portrait.jpg',
    caption: 'OMAR ABDULKADIR ARTAN',
  ),
];

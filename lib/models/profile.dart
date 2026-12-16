import 'package:flutter/widgets.dart';

class Stat {
  const Stat(this.value, this.label);
  final String value;
  final String label;
}

class SkillGroup {
  const SkillGroup({
    required this.title,
    required this.icon,
    required this.items,
  });
  final String title;
  final IconData icon;
  final List<String> items;
}

class Profile {
  const Profile({
    required this.name,
    required this.role,
    required this.headlineLead,
    required this.headlineAccent,
    required this.intro,
    required this.about,
    required this.location,
    required this.email,
    required this.githubUrl,
    required this.playStoreDeveloperUrl,
    this.linkedinUrl,
    this.resumeUrl,
    this.availableForWork = true,
    this.stats = const [],
    this.skills = const [],
  });

  final String name;
  final String role;

  /// Hero headline is split so the accent part can get the gradient treatment.
  final String headlineLead;
  final String headlineAccent;
  final String intro;
  final String about;
  final String location;
  final String email;
  final String githubUrl;
  final String playStoreDeveloperUrl;
  final String? linkedinUrl;
  final String? resumeUrl;
  final bool availableForWork;
  final List<Stat> stats;
  final List<SkillGroup> skills;
}

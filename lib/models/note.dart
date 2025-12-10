import 'package:flutter/material.dart';

class Note {
  final int id;
  final String title;
  final String? content; // Ini sekarang Teks Biasa
  final String? imageUrl; // <-- BARIS BARU DITAMBAHKAN
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    this.content,
    this.imageUrl, // <-- BARIS BARU DITAMBAHKAN
    required this.updatedAt,
  });

  // Mengubah data JSON dari server Go menjadi objek Note
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'], // Ambil 'content' sebagai string (bisa null)
      imageUrl: json['image_url'], // <-- BARIS BARU DITAMBAHKAN
      updatedAt: DateTime.parse(json['updated_at']), 
    );
  }
}
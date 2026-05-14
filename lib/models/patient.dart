// lib/models/patient.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Patient {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String symptoms;

  @HiveField(3)
  int priority; // 1-5 (1 = emergência, 5 = baixa prioridade)

  @HiveField(4)
  String status;

  @HiveField(5)
  DateTime arrivalTime;

  @HiveField(6)
  String? prescriptionPhoto;

  @HiveField(7)
  int estimatedWaitTime; // Tempo estimado em minutos

  Patient({
    this.id,
    required this.name,
    required this.symptoms,
    required this.priority,
    this.status = 'Aguardando',
    required this.arrivalTime,
    this.prescriptionPhoto,
    this.estimatedWaitTime = 0,
  });

  // toJson - Converte objeto Dart para JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symptoms': symptoms,
      'priority': priority,
      'status': status,
      'arrivalTime': arrivalTime.toIso8601String(),
      'prescriptionPhoto': prescriptionPhoto,
      'estimatedWaitTime': estimatedWaitTime,
    };
  }

  // fromJson - Converte JSON para objeto Dart
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      name: json['name'],
      symptoms: json['symptoms'],
      priority: json['priority'],
      status: json['status'] ?? 'Aguardando',
      arrivalTime: DateTime.parse(json['arrivalTime']),
      prescriptionPhoto: json['prescriptionPhoto'],
      estimatedWaitTime: json['estimatedWaitTime'] ?? 0,
    );
  }

  // ✅ CORRIGIDO: Retorna Color diretamente (não String)
  Color get priorityColor {
    switch (priority) {
      case 1:
        return Color(0xFFFF0000); // Emergência - Vermelho
      case 2:
        return Color(0xFFFF6B00); // Urgente - Laranja
      case 3:
        return Color(0xFFFFD700); // Médio - Amarelo
      default:
        return Color(0xFF00FF88); // Baixo - Verde Neon
    }
  }

  // Retorna emoji de prioridade
  String get priorityEmoji {
    switch (priority) {
      case 1:
        return '🚨';
      case 2:
        return '⚠️';
      case 3:
        return '📋';
      default:
        return '✅';
    }
  }

  // Tempo base por prioridade (em minutos)
  int get baseWaitTime {
    switch (priority) {
      case 1:
        return 5; // Emergência: 5 min
      case 2:
        return 15; // Urgente: 15 min
      case 3:
        return 30; // Médio: 30 min
      default:
        return 60; // Baixo/Rotina: 60 min
    }
  }

  // Calcula tempo estimado baseado na posição da fila
  int calculateEstimatedTime(int positionInQueue) {
    // Fórmula: tempo base + (posição - 1) * 10 minutos
    int estimatedTime = baseWaitTime + ((positionInQueue - 1) * 10);
    return estimatedTime.clamp(5, 180); // Min 5 min, Max 3 horas
  }
}

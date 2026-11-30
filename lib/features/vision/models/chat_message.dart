import 'dart:typed_data';

import 'apri_action_card.dart';

/// Повідомлення у чаті Apri (лише в памʼяті сесії).
class VisionChatMessage {
  VisionChatMessage({
    required this.isUser,
    required this.time,
    this.text,
    this.imageBytes,
    this.pendingAddFood,
    this.pendingConfirmation,
    this.actionCard,
    this.photoAnalysis,
  });

  final bool isUser;
  final DateTime time;
  final String? text;
  final Uint8List? imageBytes;

  /// Якщо не null — показати кнопку «Записати» (зазвичай після фото).
  final Map<String, dynamic>? pendingAddFood;

  /// Підтвердження так/ні без зайвого запиту до Gemini.
  final Map<String, dynamic>? pendingConfirmation;

  /// Картка дії (запис їжі, запит грамів, створена страва).
  final ApriActionCard? actionCard;

  /// Аналіз фото з масивом foods (після розбору JSON).
  final Map<String, dynamic>? photoAnalysis;

  bool get showRecordButton =>
      pendingAddFood != null && pendingAddFood!.isNotEmpty;

  bool get showYesNoButtons =>
      pendingConfirmation != null && pendingConfirmation!.isNotEmpty;

  VisionChatMessage clearedPending() => VisionChatMessage(
        isUser: isUser,
        time: time,
        text: text,
        imageBytes: imageBytes,
        pendingAddFood: null,
        pendingConfirmation: pendingConfirmation,
        actionCard: actionCard,
        photoAnalysis: photoAnalysis,
      );

  VisionChatMessage clearedConfirmation() => VisionChatMessage(
        isUser: isUser,
        time: time,
        text: text,
        imageBytes: imageBytes,
        pendingAddFood: pendingAddFood,
        pendingConfirmation: null,
        actionCard: actionCard,
        photoAnalysis: photoAnalysis,
      );
}

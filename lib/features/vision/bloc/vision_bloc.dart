import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../ai/utils/gemini_error_message.dart';
import '../models/apri_action_card.dart';
import '../models/chat_message.dart';
import '../repository/vision_repository.dart';

sealed class VisionEvent {}

final class VisionSendText extends VisionEvent {
  VisionSendText(this.text);
  final String text;
}

final class VisionSendImage extends VisionEvent {
  VisionSendImage({
    required this.bytes,
    this.mimeType = 'image/jpeg',
    this.caption = '',
  });
  final Uint8List bytes;
  final String mimeType;
  final String caption;
}

final class VisionQuickChip extends VisionEvent {
  VisionQuickChip(this.text);
  final String text;
}

final class VisionConfirmFood extends VisionEvent {
  VisionConfirmFood(this.payload);
  final Map<String, dynamic> payload;
}

final class VisionReplaceFromAndSend extends VisionEvent {
  VisionReplaceFromAndSend({
    required this.fromIndex,
    required this.text,
  });
  final int fromIndex;
  final String text;
}

final class VisionConfirmYes extends VisionEvent {}

final class VisionConfirmNo extends VisionEvent {}

class VisionChatState {
  const VisionChatState({
    this.messages = const [],
    this.isSending = false,
    this.errorMessage,
  });

  final List<VisionChatMessage> messages;
  final bool isSending;
  final String? errorMessage;

  VisionChatState copyWith({
    List<VisionChatMessage>? messages,
    bool? isSending,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VisionChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class VisionBloc extends Bloc<VisionEvent, VisionChatState> {
  VisionBloc({
    required VisionRepository repository,
    required Locale locale,
  })  : _repository = repository,
        _locale = locale,
        super(
          VisionChatState(
            messages: [
              VisionChatMessage(
                isUser: false,
                time: DateTime.now(),
                text: l10nFor(locale).visionWelcomeMessage,
              ),
            ],
          ),
        ) {
    on<VisionSendText>(_onText);
    on<VisionSendImage>(_onImage);
    on<VisionQuickChip>(_onQuick);
    on<VisionConfirmFood>(_onConfirm);
    on<VisionConfirmYes>(_onConfirmYes);
    on<VisionConfirmNo>(_onConfirmNo);
    on<VisionReplaceFromAndSend>(_onReplaceFromSend);
  }

  final VisionRepository _repository;
  final Locale _locale;

  AppLocalizations get _l10n => l10nFor(_locale);

  Future<void> _finalizeAssistantReply(
    Emitter<VisionChatState> emit,
    String t,
  ) async {
    try {
      final pendingOutcome = await _repository.tryConsumePendingUserReply(t);
      final ApriParseOutcome outcome;
      if (pendingOutcome != null) {
        outcome = pendingOutcome;
      } else {
        final raw = await _repository.sendMessage(t);
        outcome = await _repository.parseAndExecuteAction(raw);
      }
      final lines = <String>[];
      if (outcome.visibleText.trim().isNotEmpty) {
        lines.add(outcome.visibleText.trim());
      }
      if (outcome.savedToJournal && outcome.actionCard == null) {
        lines.add(_l10n.visionSavedToJournal);
      }
      final joined = lines.where((e) => e.trim().isNotEmpty).join('\n');
      emit(state.copyWith(
        messages: [
          ...state.messages,
          VisionChatMessage(
            isUser: false,
            time: DateTime.now(),
            text: joined.isEmpty ? null : joined,
            actionCard: outcome.actionCard,
            pendingConfirmation: outcome.pendingConfirmation,
          ),
        ],
        isSending: false,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: geminiErrorMessage(e, l10n: _l10n),
      ));
    }
  }

  Future<void> _onText(
    VisionSendText event,
    Emitter<VisionChatState> emit,
  ) async {
    final t = event.text.trim();
    if (t.isEmpty) return;
    emit(state.copyWith(
      messages: [
        ...state.messages,
        VisionChatMessage(isUser: true, time: DateTime.now(), text: t),
      ],
      isSending: true,
      clearError: true,
    ));
    await _finalizeAssistantReply(emit, t);
  }

  Future<void> _onReplaceFromSend(
    VisionReplaceFromAndSend event,
    Emitter<VisionChatState> emit,
  ) async {
    final t = event.text.trim();
    if (t.isEmpty) return;
    final i = event.fromIndex;
    if (i < 0 || i >= state.messages.length) return;
    final prior = state.messages.sublist(0, i);
    emit(state.copyWith(
      messages: [
        ...prior,
        VisionChatMessage(isUser: true, time: DateTime.now(), text: t),
      ],
      isSending: true,
      clearError: true,
    ));
    await _finalizeAssistantReply(emit, t);
  }

  Future<void> _onImage(
    VisionSendImage event,
    Emitter<VisionChatState> emit,
  ) async {
    emit(state.copyWith(
      messages: [
        ...state.messages,
        VisionChatMessage(
          isUser: true,
          time: DateTime.now(),
          text: event.caption.trim().isEmpty ? null : event.caption.trim(),
          imageBytes: event.bytes,
        ),
      ],
      isSending: true,
      clearError: true,
    ));
    try {
      final raw = await _repository.sendMessage(
        event.caption,
        imageBytes: event.bytes,
        imageMimeType: event.mimeType,
      );
      final outcome =
          await _repository.parseAndExecuteAction(raw, fromImage: true);

      var pending = outcome.pendingAddFood;
      String apriText = outcome.visibleText.trim();
      if (outcome.savedToJournal && pending == null) {
        if (apriText.isEmpty) {
          apriText = _l10n.visionSavedToJournal;
        } else {
          apriText = '$apriText\n${_l10n.visionSavedToJournal}'.trim();
        }
      }

      emit(state.copyWith(
        messages: [
          ...state.messages,
          VisionChatMessage(
            isUser: false,
            time: DateTime.now(),
            text: apriText.isEmpty ? null : apriText,
            pendingAddFood: pending,
            actionCard: outcome.actionCard,
            photoAnalysis: outcome.photoAnalysis,
            pendingConfirmation: outcome.pendingConfirmation,
          ),
        ],
        isSending: false,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: geminiErrorMessage(e, l10n: _l10n),
      ));
    }
  }

  Future<void> _onQuick(
    VisionQuickChip event,
    Emitter<VisionChatState> emit,
  ) async {
    add(VisionSendText(event.text));
  }

  Future<void> _onConfirmNo(
    VisionConfirmNo event,
    Emitter<VisionChatState> emit,
  ) async {
    await _applyConfirmationOutcome(emit, await _repository.confirmPendingNo());
  }

  Future<void> _onConfirmYes(
    VisionConfirmYes event,
    Emitter<VisionChatState> emit,
  ) async {
    await _applyConfirmationOutcome(emit, await _repository.confirmPendingYes());
  }

  Future<void> _applyConfirmationOutcome(
    Emitter<VisionChatState> emit,
    ApriParseOutcome outcome,
  ) async {
    final mapped = state.messages.map((m) {
      if (m.showYesNoButtons) return m.clearedConfirmation();
      return m;
    }).toList();
    final lines = <String>[];
    if (outcome.visibleText.trim().isNotEmpty) {
      lines.add(outcome.visibleText.trim());
    }
    if (outcome.savedToJournal) {
      lines.add(_l10n.visionSavedToJournal);
    }
    final joined = lines.where((e) => e.trim().isNotEmpty).join('\n');
    emit(state.copyWith(
      messages: [
        ...mapped,
        VisionChatMessage(
          isUser: false,
          time: DateTime.now(),
          text: joined.isEmpty ? null : joined,
        ),
      ],
      isSending: false,
      clearError: true,
    ));
  }

  Future<void> _onConfirm(
    VisionConfirmFood event,
    Emitter<VisionChatState> emit,
  ) async {
    emit(state.copyWith(isSending: true, clearError: true));
    try {
      final prior = List<VisionChatMessage>.from(state.messages);
      await _repository.executeAction(event.payload);
      final mapped = prior.map((m) {
        if (m.showRecordButton) return m.clearedPending();
        return m;
      }).toList();
      final mealDoc =
          _repository.mealTypeFromActionJson(event.payload['meal']?.toString());
      final gramsRaw = event.payload['grams'];
      final grams = gramsRaw is num ? gramsRaw.round() : 100;
      final calRaw = event.payload['calories'] ?? event.payload['kcal'];
      final cal = calRaw is num ? calRaw.round() : 0;
      final foodRaw = (event.payload['food']?.toString() ?? '').trim();
      final protRaw = event.payload['protein'] ?? event.payload['proteins'];
      final fatRaw = event.payload['fat'] ?? event.payload['fats'];
      final carbRaw = event.payload['carbs'] ?? event.payload['carb'];
      emit(state.copyWith(
        messages: [
          ...mapped,
          VisionChatMessage(
            isUser: false,
            time: DateTime.now(),
            text: _l10n.visionRecordedToJournal,
            actionCard: ApriActionCard(
              kind: ApriActionCard.addFood,
              foodName:
                  foodRaw.isNotEmpty ? foodRaw : _l10n.visionDefaultDishName,
              mealLabel: _l10n.mealLabel(mealDoc),
              grams: grams.toDouble(),
              calories: cal.toDouble(),
              protein: protRaw is num ? protRaw.toDouble() : null,
              fat: fatRaw is num ? fatRaw.toDouble() : null,
              carbs: carbRaw is num ? carbRaw.toDouble() : null,
            ),
          ),
        ],
        isSending: false,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: geminiErrorMessage(e, l10n: _l10n),
      ));
    }
  }

  @override
  Future<void> close() {
    _repository.resetChatSession();
    return super.close();
  }
}

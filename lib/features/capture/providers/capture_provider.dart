import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../dashboard/data/record_repository.dart';
import '../domain/process_response.dart';

class CaptureState {
  const CaptureState({
    this.frontImage,
    this.backImage,
    this.sideImage,
    this.isProcessing = false,
    this.error,
  });

  final File? frontImage;
  final File? backImage;
  final File? sideImage;
  final bool isProcessing;
  final String? error;

  bool get hasAnyImage =>
      frontImage != null || backImage != null || sideImage != null;

  List<File> get selectedImages => [?frontImage, ?backImage, ?sideImage];

  CaptureState copyWith({
    File? frontImage,
    File? backImage,
    File? sideImage,
    bool? isProcessing,
    String? error,
  }) =>
      CaptureState(
        frontImage: frontImage ?? this.frontImage,
        backImage: backImage ?? this.backImage,
        sideImage: sideImage ?? this.sideImage,
        isProcessing: isProcessing ?? this.isProcessing,
        error: error,
      );
}

class CaptureNotifier extends AutoDisposeNotifier<CaptureState> {
  final _picker = ImagePicker();

  @override
  CaptureState build() => const CaptureState();

  Future<void> pickImage(String slot, ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;
    final file = File(picked.path);
    state = switch (slot) {
      'front' => state.copyWith(frontImage: file, error: null),
      'back' => state.copyWith(backImage: file, error: null),
      'side' => state.copyWith(sideImage: file, error: null),
      _ => state,
    };
  }

  Future<ProcessResponse?> process() async {
    if (!state.hasAnyImage) return null;
    state = state.copyWith(isProcessing: true, error: null);
    try {
      final result = await ref
          .read(recordRepositoryProvider)
          .processImages(state.selectedImages);
      state = state.copyWith(isProcessing: false);
      return result;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return null;
    }
  }
}

final captureProvider =
    NotifierProvider.autoDispose<CaptureNotifier, CaptureState>(
  () => CaptureNotifier(),
);

// lib/features/social/presentation/pages/social_create_post_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../data/models/post_model.dart';
import '../../data/models/social_user_model.dart';
import '../../data/services/social_service.dart';

class SocialCreatePostPage extends StatefulWidget {
  final SocialUserModel currentUser;
  const SocialCreatePostPage({super.key, required this.currentUser});

  @override
  State<SocialCreatePostPage> createState() => _SocialCreatePostPageState();
}

class _SocialCreatePostPageState extends State<SocialCreatePostPage> {
  final TextEditingController _textController = TextEditingController();
  File? _mediaFile;
  PostType _selectedType = PostType.text;
  bool _isPublishing = false;
  VideoPlayerController? _videoController;
  double _statusMaxDuration = 30.0; // secondes

  @override
  void dispose() {
    _videoController?.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia({required bool isVideo}) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _mediaFile = File(picked.path);
        _selectedType = isVideo ? PostType.video : PostType.image;
      });

      if (isVideo) {
        _videoController?.dispose();
        _videoController = VideoPlayerController.file(_mediaFile!)
          ..initialize().then((_) {
            // Limiter la durée si c’est un status
            if (_selectedType == PostType.status &&
                _videoController!.value.duration.inSeconds > _statusMaxDuration) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Status limité à 30s, la vidéo sera coupée.")),
              );
            }
            setState(() {});
          });
      }
    }
  }

  Future<void> _publishPost() async {
    if (_textController.text.trim().isEmpty && _mediaFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ajoute un texte ou un média avant de publier.")),
      );
      return;
    }

    setState(() => _isPublishing = true);

    try {
      File? trimmedFile = _mediaFile;
      // TODO : couper la vidéo pour status si > 30 sec avec ffmpeg ou autre
      await SocialService.addPost(
        author: widget.currentUser,
        content: _textController.text.trim(),
        mediaFile: trimmedFile,
        type: _selectedType,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Publication envoyée dans ${_selectedType == PostType.status ? 'Status' : 'Fil d’actualité'} 🎉")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la publication : $e")),
      );
    } finally {
      setState(() => _isPublishing = false);
    }
  }

  Widget _buildMediaPreview() {
    if (_mediaFile == null) return const SizedBox.shrink();

    if (_selectedType == PostType.image) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(_mediaFile!, height: 300, width: double.infinity, fit: BoxFit.cover),
      );
    }

    if (_selectedType == PostType.video && _videoController != null && _videoController!.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
            VideoProgressIndicator(
              _videoController!,
              allowScrubbing: true,
              padding: const EdgeInsets.all(8),
              colors: const VideoProgressColors(
                playedColor: Colors.cyanAccent,
                backgroundColor: Colors.white24,
                bufferedColor: Colors.white38,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: Icon(
                  _videoController!.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                  color: Colors.cyanAccent,
                  size: 36,
                ),
                onPressed: () {
                  setState(() {
                    _videoController!.value.isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text("Créer un post"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _textController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Exprime-toi...",
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.07),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildMediaPreview(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickMedia(isVideo: false),
                    icon: const Icon(Icons.photo, color: Colors.black),
                    label: const Text("Image"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pickMedia(isVideo: true),
                    icon: const Icon(Icons.videocam, color: Colors.black),
                    label: const Text("Vidéo"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isPublishing ? null : _publishPost,
                    icon: _isPublishing
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send, color: Colors.black),
                    label: Text(_isPublishing ? "Publication..." : "Publier"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // 🔹 Sélection du type de publication : feed ou status
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Fil d’actualité'),
                    selected: _selectedType != PostType.status,
                    onSelected: (v) {
                      setState(() {
                        if (v) _selectedType = PostType.text; // feed par défaut
                      });
                    },
                    selectedColor: Colors.cyanAccent,
                    labelStyle: const TextStyle(color: Colors.black),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Status'),
                    selected: _selectedType == PostType.status,
                    onSelected: (v) {
                      setState(() {
                        if (v) _selectedType = PostType.status;
                      });
                    },
                    selectedColor: Colors.cyanAccent,
                    labelStyle: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
              if (_selectedType == PostType.status)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    "Status limité à 30 secondes",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

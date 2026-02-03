import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';

import '../../../core/models/contest_model.dart';
import '../../../core/providers/contest_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class SubmissionUploadScreen extends StatefulWidget {
  final Contest contest;

  const SubmissionUploadScreen({super.key, required this.contest});

  @override
  State<SubmissionUploadScreen> createState() => _SubmissionUploadScreenState();
}

class _SubmissionUploadScreenState extends State<SubmissionUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();
  final _imagePicker = ImagePicker();
  XFile? _selectedFile;
  bool _isUploading = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    try {
      XFile? file;
      
      if (widget.contest.contestType == AppConstants.typePhoto) {
        file = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 85,
        );
      } else {
        file = await _imagePicker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 5),
        );
      }

      if (file != null) {
        try {
          // Read the file size using readAsBytes to avoid path issues
          final bytes = await file.readAsBytes();
          if (bytes.length > AppConstants.maxFileSize) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File is too large. Max size is 50MB'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          setState(() {
            _selectedFile = file;
          });
        } catch (fileError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error reading file: $fileError'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleSubmit() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    final authProvider = context.read<AuthProvider>();
    final contestProvider = context.read<ContestProvider>();

    // Read file bytes to avoid path issues on Android
    final fileBytes = await _selectedFile!.readAsBytes();
    final fileName = _selectedFile!.name;

    final error = await contestProvider.submitEntry(
      contestId: widget.contest.id,
      userId: authProvider.currentUser!.id,
      fileBytes: fileBytes,
      fileName: fileName,
      caption: _captionController.text.trim(),
      mediaType: widget.contest.contestType,
    );

    if (!mounted) return;

    setState(() => _isUploading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entry submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Entry'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.contest.title,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Submit your ${widget.contest.contestType}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Media Picker
              GestureDetector(
                onTap: _pickMedia,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                  child: _selectedFile == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              widget.contest.contestType == AppConstants.typePhoto
                                  ? Icons.add_photo_alternate
                                  : Icons.videocam,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tap to select ${widget.contest.contestType}',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: widget.contest.contestType == AppConstants.typePhoto
                              ? FutureBuilder<List<int>>(
                                  future: _selectedFile!.readAsBytes(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return Image.memory(
                                        Uint8List.fromList(snapshot.data!),
                                        fit: BoxFit.cover,
                                      );
                                    }
                                    return const Center(child: CircularProgressIndicator());
                                  },
                                )
                              : Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      color: Colors.black,
                                      child: const Center(
                                        child: Icon(
                                          Icons.play_circle_outline,
                                          size: 64,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 16,
                                      child: Text(
                                        'Video selected',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                ),
              ),

              if (_selectedFile != null) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _pickMedia,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Change File'),
                ),
              ],

              const SizedBox(height: 24),

              // Caption
              CustomTextField(
                controller: _captionController,
                label: 'Caption (optional)',
                maxLines: 3,
                maxLength: 200,
                validator: (value) {
                  return null; // Caption is optional
                },
              ),

              const SizedBox(height: 32),

              CustomButton(
                text: 'Submit Entry',
                onPressed: _isUploading ? null : _handleSubmit,
                isLoading: _isUploading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

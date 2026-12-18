import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdfx/pdfx.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class PdfViewerScreen extends StatefulWidget {
  final String title;
  final String course;
  final String filePath;

  const PdfViewerScreen({
    super.key,
    required this.title,
    required this.course,
    required this.filePath,
  });

  static void open(
    BuildContext context, {
    required String title,
    required String course,
    required String filePath,
  }) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PdfViewerScreen(title: title, course: course, filePath: filePath),
      ),
    );
  }

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PdfControllerPinch? _pdfController;
  int _actualPageNumber = 1;
  int _allPagesCount = 0;
  bool _hasError = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _initPdf();
  }

  Future<void> _initPdf() async {
    try {
      final file = File(widget.filePath);
      if (await file.exists()) {
        final document = await PdfDocument.openFile(widget.filePath);
        if (!mounted) {
          await document.close();
          return;
        }
        _pdfController = PdfControllerPinch(
          document: Future.value(document),
          initialPage: 1,
        );
        setState(() {
          _allPagesCount = document.pagesCount;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _hasError = true;
          _errorMessage =
              "El archivo aún no ha sido descargado en el dispositivo.";
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        backgroundColor: AppTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            LucideIcons.arrowLeft,
            color: AppTheme.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontFamily: 'HubSans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.course,
              style: TextStyle(
                fontFamily: 'HubSans',
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          if (_allPagesCount > 0)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.pastelSand,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: Text(
                  "$_actualPageNumber / $_allPagesCount",
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: AppTheme.borderSubtle, height: 1.0),
        ),
      ),
      body: _hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.pastelPeach,
                        border: Border.all(
                          color: AppTheme.borderSubtle,
                          width: 1.0,
                        ),
                      ),
                      child: Icon(
                        LucideIcons.fileX2,
                        color: AppTheme.pastelPeachText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Archivo No Disponible",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.pastelSage,
                        foregroundColor: AppTheme.pastelSageText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(
                            color: AppTheme.borderSubtle,
                            width: 1.0,
                          ),
                        ),
                      ),
                      child: const Text("Regresar"),
                    ),
                  ],
                ),
              ),
            )
          : _pdfController == null
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.textPrimary,
              ),
            )
          : PdfViewPinch(
              controller: _pdfController!,
              onPageChanged: (page) {
                setState(() {
                  _actualPageNumber = page;
                });
              },
            ),
    );
  }
}

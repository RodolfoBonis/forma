import 'package:forma_gallery/forma_gallery.dart';
import 'package:forma_gallery/gallery_catalog.dart';
import 'package:forma_gallery/gallery_themes.dart';
import 'package:material_ui/material_ui.dart';

/// Forma Design System — custom gallery & docs showcase.
void main() {
  runApp(GalleryApp(root: galleryRoot, themes: galleryThemes));
}

import 'package:dotted_border/dotted_border.dart';
import 'package:material_ui/material_ui.dart';

class FileNamePreview extends StatelessWidget {
  const FileNamePreview({super.key, required this.filePath});

  final String? filePath;

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: const .circular(12),
        color: Theme.of(context).colorScheme.primary,
        strokeWidth: 2,
        strokeCap: .round,
        dashPattern: filePath == null ? const [6.9] : const [1000, 0],
      ),
      child: Container(
        width: MediaQuery.sizeOf(context).width * 0.8,
        constraints: const BoxConstraints(minWidth: 100, maxWidth: 600),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: filePath != null
              ? Theme.brightnessOf(context) == .dark
                    ? Colors.black87
                    : Colors.white70
              : null,
          borderRadius: const .all(.circular(12)),
        ),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(
            child: filePath == null
                ? const Column(
                    mainAxisAlignment: .center,
                    children: [
                      Text('No File Selected'),
                      SizedBox(height: 10),
                      Text('Drag & Drop file here'),
                      SizedBox(height: 10),
                      Icon(Icons.file_download_outlined),
                    ],
                  )
                : Text(
                    filePath!.split(RegExp(r'[/\\]')).last,
                    textAlign: .center,
                  ),
          ),
        ),
      ),
    );
  }
}

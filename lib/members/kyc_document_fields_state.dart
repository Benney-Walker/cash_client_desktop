import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'choose_image_box.dart';
import 'chosen_image.dart';
import 'kyc_document_draft.dart';
import 'kyc_document_fields.dart';
import 'kyc_drop_target.dart';
import 'kyc_image_picker.dart';
import 'member_models.dart';
import 'upper_case_formatter.dart';

/// The state of [KycDocumentFields].
class KycDocumentFieldsState extends State<KycDocumentFields> {
  KycDocumentDraft get _draft => widget.draft;
  String get _k => widget.keyPrefix;

  Future<void> _choose() async {
    final result = await widget.pickImage();
    if (result == null || !mounted) return;
    _draft.takePicked(result);
  }

  Future<void> _dropped(List<XFile> files) async {
    final result = await checkDroppedImage(files);
    if (!mounted || (result.$1 == null && result.$2 == null)) return;
    _draft.takePicked(result);
  }

  Widget _pictureArea(KycImage? image, {required bool hovering}) {
    return image == null
        ? ChooseImageBox(keyPrefix: _k, onTap: _choose, hovering: hovering)
        : ChosenImage(
            keyPrefix: _k,
            image: image,
            hovering: hovering,
            onReplace: _choose,
            onRemove: () => _draft.image = null,
          );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        final type = _draft.type;
        final image = _draft.image;
        final imageProblem = _draft.imageProblem;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<KycDocumentType>(
                    key: Key('$_k.documentType'),
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Document'),
                    items: [
                      for (final option in KycDocumentType.values)
                        DropdownMenuItem(
                          value: option,
                          child: Text(option.label),
                        ),
                    ],
                    onChanged: (value) => _draft.type = value,
                    validator: (value) =>
                        value == null ? 'Choose the document' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: Key('$_k.idNumber'),
                    controller: _draft.idNumber,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(50),
                      UpperCaseFormatter(),
                    ],
                    decoration: InputDecoration(
                      labelText: 'ID number',
                      hintText: type?.example,
                    ),
                    validator: (value) =>
                        type == null ? null : type.problemWith(value ?? ''),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormField<KycImage>(
              validator: (_) => _draft.image == null
                  ? 'Choose a picture of the ID document'
                  : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.acceptDrops)
                    KycDropTarget(
                      onDropped: _dropped,
                      builder: (context, hovering) =>
                          _pictureArea(image, hovering: hovering),
                    )
                  else
                    _pictureArea(image, hovering: false),
                  // The "choose a picture" error only matters while none is
                  // chosen; it would otherwise linger until the next check.
                  for (final problem in [
                    imageProblem,
                    if (image == null) field.errorText,
                  ])
                    if (problem != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        problem,
                        key: problem == imageProblem
                            ? Key('$_k.imageProblem')
                            : null,
                        style: textTheme.bodySmall
                            ?.copyWith(color: scheme.error),
                      ),
                    ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

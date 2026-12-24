import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../servis/atlar.dart';
import '../tema.dart';

/// Yeni at ekleme: ad zorunlu, açıklama ve fotoğraf isteğe bağlı.
/// Kaydedilince atın adını geri döndürür.
class AtEkleSayfasi extends StatefulWidget {
  const AtEkleSayfasi({super.key});
  @override
  State<AtEkleSayfasi> createState() => _AtEkleSayfasiState();
}

class _AtEkleSayfasiState extends State<AtEkleSayfasi> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _aciklama = TextEditingController();
  String? _foto;
  bool _kaydediliyor = false;

  Future<void> _fotoSec() async {
    final secilen = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900, // telefonda yer kaplamasın
      imageQuality: 85,
    );
    if (secilen != null) setState(() => _foto = secilen.path);
  }

  Future<void> _kaydet() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _kaydediliyor = true);
    await AtDeposu.instance.ekle(_ad.text, _aciklama.text, _foto);
    if (mounted) Navigator.pop(context, _ad.text.trim());
  }

  @override
  void dispose() {
    _ad.dispose();
    _aciklama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Yeni At Ekle',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: GestureDetector(
              onTap: _fotoSec,
              child: Container(
                width: 180,
                height: 225,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Renk.eyer.withValues(alpha: .4),
                    width: 1.5,
                  ),
                ),
                child: _foto == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 40,
                            color: Renk.eyer,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Fotoğraf seç',
                            style: TextStyle(
                              color: Renk.eyer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '(isteğe bağlı)',
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : Image.file(File(_foto!), fit: BoxFit.cover),
              ),
            ),
          ),
          if (_foto != null)
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _foto = null),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Fotoğrafı kaldır'),
              ),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ad,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Atın adı *',
              hintText: 'ör. Yıldız',
            ),
            validator: (d) {
              if (d == null || d.trim().isEmpty) return 'Atın adını yazın';
              if (AtDeposu.instance.adVarMi(d)) {
                return 'Bu isimde bir at zaten var';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _aciklama,
            maxLength: 30,
            decoration: const InputDecoration(
              labelText: 'Kısa açıklama',
              hintText: 'ör. Doru kısrak, 8 yaşında',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _kaydediliyor ? null : _kaydet,
            icon: const Icon(Icons.check),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Kaydet', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bilgiler ve fotoğraf sadece bu telefonda saklanır.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

/// Fotoğrafı olmayan atlar için baş harfli sade bir görsel.
class AtResmi extends StatelessWidget {
  final At at;
  const AtResmi(this.at, {super.key});

  @override
  Widget build(BuildContext context) {
    final resim = at.resim;
    if (resim != null) {
      return Image(
        image: resim,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      );
    }
    return Container(
      color: Renk.orman,
      alignment: Alignment.center,
      child: Text(
        at.ad.characters.first.toUpperCase(),
        style: const TextStyle(
          color: Renk.krem,
          fontSize: 56,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

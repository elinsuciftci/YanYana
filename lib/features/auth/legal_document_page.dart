import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({
    super.key,
    required this.title,
    required this.sections,
  });

  final String title;
  final List<LegalSection> sections;

  static void openPrivacy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LegalDocumentPage(
          title: 'Gizlilik Politikası',
          sections: _privacySections,
        ),
      ),
    );
  }

  static void openTerms(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LegalDocumentPage(
          title: 'Kullanım Koşulları',
          sections: _termsSections,
        ),
      ),
    );
  }

  static const _privacySections = [
    LegalSection(
      heading: 'Veri toplama',
      body:
          'YanYana; hesap oluşturma, profil bilgileri ve platform kullanımı '
          'için gerekli kişisel verileri toplar. Konum ve erişilebilirlik '
          'tercihleri yalnızca sizin onayınızla işlenir.',
    ),
    LegalSection(
      heading: 'Veri saklama',
      body:
          'Verileriniz Firebase altyapısında güvenli şekilde saklanır. '
          'Son kullanılan giriş e-postaları yalnızca cihazınızda tutulur; '
          'sunucuda e-posta araması yapılmaz.',
    ),
    LegalSection(
      heading: 'Haklarınız',
      body:
          'Verilerinize erişme, düzeltme ve silme talebinde bulunabilirsiniz. '
          'Sorularınız için destek@yanyana.app adresine yazabilirsiniz.',
    ),
  ];

  static const _termsSections = [
    LegalSection(
      heading: 'Hizmet kullanımı',
      body:
          'YanYana topluluk destek platformudur. Hesabınızı başkalarına '
          'devredemez, yasa dışı veya zararlı içerik paylaşamazsınız.',
    ),
    LegalSection(
      heading: 'Hesap güvenliği',
      body:
          'Şifrenizi gizli tutmak sizin sorumluluğunuzdadır. Güçlü şifre '
          'kullanın ve şüpheli aktivite durumunda bize bildirin.',
    ),
    LegalSection(
      heading: 'Sorumluluk',
      body:
          'Platform “olduğu gibi” sunulur. Acil durumlarda 112 gibi resmi '
          'hatları aramanız gerekir; YanYana acil müdahale hizmeti değildir.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YanYanaColors.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: YanYanaColors.background,
        foregroundColor: YanYanaColors.textDark,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 20),
        itemBuilder: (_, i) {
          final section = sections[i];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                section.heading,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: YanYanaColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                section.body,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: YanYanaColors.textMuted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class LegalSection {
  const LegalSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

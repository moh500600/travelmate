import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../ui.dart';

class Dua {
  final String title, text, source;
  const Dua(this.title, this.text, this.source);
}

const List<Dua> travelDuas = [
  Dua('دعاء الركوب والسفر',
      'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.',
      'رواه مسلم'),
  Dua('دعاء السفر',
      'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى. اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا وَاطْوِ عَنَّا بُعْدَهُ. اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الْأَهْلِ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ، وَكَآبَةِ الْمَنْظَرِ، وَسُوءِ الْمُنْقَلَبِ فِي الْمَالِ وَالْأَهْلِ.',
      'رواه مسلم'),
  Dua('التكبير عند الصعود والتسبيح عند الهبوط',
      'كَانَ النَّبِيُّ ﷺ إِذَا صَعِدَ مَكَانًا كَبَّرَ، وَإِذَا هَبَطَ سَبَّحَ.\nفَتَقُولُ عِنْدَ الصُّعُودِ: «اللهُ أَكْبَر»، وَعِنْدَ النُّزُولِ: «سُبْحَانَ الله».',
      'رواه أبو داود'),
  Dua('دعاء دخول القرية أو البلدة',
      'اللَّهُمَّ رَبَّ السَّمَاوَاتِ السَّبْعِ وَمَا أَظْلَلْنَ، وَرَبَّ الْأَرَضِينَ السَّبْعِ وَمَا أَقْلَلْنَ، وَرَبَّ الشَّيَاطِينِ وَمَا أَضْلَلْنَ، وَرَبَّ الرِّيَاحِ وَمَا ذَرَيْنَ، أَسْأَلُكَ خَيْرَ هَذِهِ الْقَرْيَةِ وَخَيْرَ أَهْلِهَا، وَأَعُوذُ بِكَ مِنْ شَرِّهَا وَشَرِّ أَهْلِهَا.',
      'رواه مسلم'),
  Dua('ما يقوله عند الرجوع من السفر',
      'آيِبُونَ، تَائِبُونَ، عَابِدُونَ، لِرَبِّنَا حَامِدُونَ.',
      'رواه مسلم'),
  Dua('المسافر يستودع أهله',
      'أَسْتَوْدِعُكَ اللَّهَ الَّذِي لَا يَضِيعُ وَدَائِعُهُ.',
      'رواه مسلم'),
  Dua('المقيم يستودع المسافر',
      'أَسْتَوْدِعُ اللَّهَ دِينَكَ وَأَمَانَتَكَ وَخَوَاتِيمَ عَمَلِكَ.',
      'رواه أبو داود'),
  Dua('دعاء الاستيقاظ في السفر',
      'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
      'رواه البخاري'),
];

class TravelDuasScreen extends StatelessWidget {
  const TravelDuasScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('أدعية السفر'),
      Expanded(child: PagePad(children: [
        Text('أدعية ثابتة عن النبي ﷺ تُقرأ عند السفر، محفوظة داخل التطبيق وتشتغل بدون نت.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.muted)),
        const SizedBox(height: 12),
        for (final d in travelDuas) Padding(padding: const EdgeInsets.only(bottom: 12), child: TmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 15,
                fontWeight: FontWeight.w800, color: p.ink))),
              GestureDetector(onTap: () {
                Clipboard.setData(ClipboardData(text: d.text));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('انسخ الدعاء', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                  behavior: SnackBarBehavior.floating));
              }, child: Icon(Icons.copy_rounded, size: 17, color: p.primary)),
            ]),
            const SizedBox(height: 10),
            Text(d.text, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: 'Tajawal',
              fontSize: 17, height: 2.1, color: p.ink)),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(99)),
              child: Text(d.source, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.primary))),
          ]))),
      ])),
    ]));
  }
}

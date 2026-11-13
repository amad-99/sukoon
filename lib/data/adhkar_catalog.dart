import '../models/adhkar_models.dart';

/// Curated morning, evening, and post-prayer adhkar (Hisn al-Muslim style).
/// Arabic is primary; meanings are provided for en / ar / ku.
class AdhkarCatalog {
  AdhkarCatalog._();

  static List<AdhkarEntry> forCategory(AdhkarCategory category) {
    return all.where((e) => e.category == category).toList(growable: false);
  }

  static const List<AdhkarEntry> all = [
    // ── Morning ──────────────────────────────────────────────
    AdhkarEntry(
      id: 'm1',
      category: AdhkarCategory.morning,
      arabic:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translations: {
        'en':
            'We have entered the morning and the dominion belongs to Allah. All praise is for Allah. There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He is over all things competent.',
        'ar':
            'دخلنا في الصباح وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.',
        'ku':
            'بەیانیمان کرد و دەسەڵات هی خوایە، سوپاس بۆ خوا، هیچ خوایەک نییە جگە لە خوای تاک کە هاوبەشی نییە، دەسەڵات و سوپاس هی ئەون و ئەو لەسەر هەموو شتێک توانای هەیە.',
      },
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'm2',
      category: AdhkarCategory.morning,
      arabic:
          'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
      translations: {
        'en':
            'O Allah, by You we enter the morning, by You we enter the evening, by You we live, by You we die, and to You is the resurrection.',
        'ar':
            'اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور.',
        'ku':
            'خوایە، بە تۆ بەیانیمان کرد، بە تۆ ئێوارەمان کرد، بە تۆ دەژین، بە تۆ دەمرین و گەڕانەوە بۆ لای تۆیە.',
      },
      reference: 'Tirmidhi',
    ),
    AdhkarEntry(
      id: 'm3',
      category: AdhkarCategory.morning,
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      translations: {
        'en':
            'O Allah, You are my Lord; there is no god but You. You created me and I am Your servant. I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for none forgives sins but You. (Sayyid al-Istighfar)',
        'ar':
            'سيد الاستغفار: اللهم أنت ربي لا إله إلا أنت… فاغفر لي فإنه لا يغفر الذنوب إلا أنت.',
        'ku':
            'سەروەری داوای لێخۆشبوون: خوایە تۆ پەروەردگارمی، هیچ خوایەک نییە جگە لە تۆ… لێم خۆش بە، چونکە تەنها تۆ گوناهان لێدەبووریت.',
      },
      reference: 'Bukhari',
    ),
    AdhkarEntry(
      id: 'm4',
      category: AdhkarCategory.morning,
      arabic:
          'اللَّهُ لَا إِلٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      translations: {
        'en': 'Ayat al-Kursi (Qur’an 2:255).',
        'ar': 'آية الكرسي (البقرة: ٢٥٥).',
        'ku': 'ئایەتی کورسی (بەقەرە: ٢٥٥).',
      },
      reference: 'Qur’an 2:255',
    ),
    AdhkarEntry(
      id: 'm5',
      category: AdhkarCategory.morning,
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      translations: {
        'en': 'Surah Al-Ikhlas.',
        'ar': 'سورة الإخلاص.',
        'ku': 'سورەتی ئیخلاسی.',
      },
      repeatCount: 3,
      reference: 'Qur’an 112',
    ),
    AdhkarEntry(
      id: 'm6',
      category: AdhkarCategory.morning,
      arabic:
          'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      translations: {
        'en': 'Surah Al-Falaq.',
        'ar': 'سورة الفلق.',
        'ku': 'سورەتی فەلەق.',
      },
      repeatCount: 3,
      reference: 'Qur’an 113',
    ),
    AdhkarEntry(
      id: 'm7',
      category: AdhkarCategory.morning,
      arabic:
          'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
      translations: {
        'en': 'Surah An-Nas.',
        'ar': 'سورة الناس.',
        'ku': 'سورەتی ناس.',
      },
      repeatCount: 3,
      reference: 'Qur’an 114',
    ),
    AdhkarEntry(
      id: 'm8',
      category: AdhkarCategory.morning,
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      translations: {
        'en':
            'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, All-Knowing.',
        'ar':
            'باسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.',
        'ku':
            'بە ناوی ئەو خوایە کە لەگەڵ ناوی ئەو هیچ شتێک لە زەوی و ئاسمان زیان ناگەیەنێت، و ئەو بیستەر و زانایە.',
      },
      repeatCount: 3,
      reference: 'Abu Dawud, Tirmidhi',
    ),
    AdhkarEntry(
      id: 'm9',
      category: AdhkarCategory.morning,
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      translations: {
        'en': 'Glory is to Allah and praise is to Him.',
        'ar': 'سبحان الله وبحمده.',
        'ku': 'پاکی و سوپاس بۆ خوا.',
      },
      repeatCount: 100,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'm10',
      category: AdhkarCategory.morning,
      arabic:
          'لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translations: {
        'en':
            'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He is over all things competent.',
        'ar':
            'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.',
        'ku':
            'هیچ خوایەک نییە جگە لە خوای تاک کە هاوبەشی نییە؛ دەسەڵات و سوپاس هی ئەون و ئەو لەسەر هەموو شتێک توانای هەیە.',
      },
      repeatCount: 10,
      reference: 'Bukhari, Muslim',
    ),

    // ── Evening ──────────────────────────────────────────────
    AdhkarEntry(
      id: 'e1',
      category: AdhkarCategory.evening,
      arabic:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translations: {
        'en':
            'We have entered the evening and the dominion belongs to Allah. All praise is for Allah. There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He is over all things competent.',
        'ar':
            'دخلنا في المساء وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.',
        'ku':
            'ئێوارەمان کرد و دەسەڵات هی خوایە، سوپاس بۆ خوا، هیچ خوایەک نییە جگە لە خوای تاک کە هاوبەشی نییە، دەسەڵات و سوپاس هی ئەون و ئەو لەسەر هەموو شتێک توانای هەیە.',
      },
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'e2',
      category: AdhkarCategory.evening,
      arabic:
          'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
      translations: {
        'en':
            'O Allah, by You we enter the evening, by You we enter the morning, by You we live, by You we die, and to You is the final return.',
        'ar':
            'اللهم بك أمسينا وبك أصبحنا وبك نحيا وبك نموت وإليك المصير.',
        'ku':
            'خوایە، بە تۆ ئێوارەمان کرد، بە تۆ بەیانیمان کرد، بە تۆ دەژین، بە تۆ دەمرین و گەڕانەوە بۆ لای تۆیە.',
      },
      reference: 'Tirmidhi',
    ),
    AdhkarEntry(
      id: 'e3',
      category: AdhkarCategory.evening,
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      translations: {
        'en':
            'O Allah, You are my Lord; there is no god but You. You created me and I am Your servant… so forgive me, for none forgives sins but You. (Sayyid al-Istighfar)',
        'ar':
            'سيد الاستغفار: اللهم أنت ربي لا إله إلا أنت… فاغفر لي فإنه لا يغفر الذنوب إلا أنت.',
        'ku':
            'سەروەری داوای لێخۆشبوون: خوایە تۆ پەروەردگارمی… لێم خۆش بە، چونکە تەنها تۆ گوناهان لێدەبووریت.',
      },
      reference: 'Bukhari',
    ),
    AdhkarEntry(
      id: 'e4',
      category: AdhkarCategory.evening,
      arabic:
          'اللَّهُ لَا إِلٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      translations: {
        'en': 'Ayat al-Kursi (Qur’an 2:255).',
        'ar': 'آية الكرسي (البقرة: ٢٥٥).',
        'ku': 'ئایەتی کورسی (بەقەرە: ٢٥٥).',
      },
      reference: 'Qur’an 2:255',
    ),
    AdhkarEntry(
      id: 'e5',
      category: AdhkarCategory.evening,
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      translations: {
        'en': 'Surah Al-Ikhlas.',
        'ar': 'سورة الإخلاص.',
        'ku': 'سورەتی ئیخلاسی.',
      },
      repeatCount: 3,
      reference: 'Qur’an 112',
    ),
    AdhkarEntry(
      id: 'e6',
      category: AdhkarCategory.evening,
      arabic:
          'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      translations: {
        'en': 'Surah Al-Falaq.',
        'ar': 'سورة الفلق.',
        'ku': 'سورەتی فەلەق.',
      },
      repeatCount: 3,
      reference: 'Qur’an 113',
    ),
    AdhkarEntry(
      id: 'e7',
      category: AdhkarCategory.evening,
      arabic:
          'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
      translations: {
        'en': 'Surah An-Nas.',
        'ar': 'سورة الناس.',
        'ku': 'سورەتی ناس.',
      },
      repeatCount: 3,
      reference: 'Qur’an 114',
    ),
    AdhkarEntry(
      id: 'e8',
      category: AdhkarCategory.evening,
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      translations: {
        'en':
            'I seek refuge in the perfect words of Allah from the evil of what He has created.',
        'ar': 'أعوذ بكلمات الله التامات من شر ما خلق.',
        'ku':
            'پەنا دەگرم بە وشە تەواوەکانی خوا لە خراپەی ئەوەی دروستی کردووە.',
      },
      repeatCount: 3,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'e9',
      category: AdhkarCategory.evening,
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      translations: {
        'en': 'Glory is to Allah and praise is to Him.',
        'ar': 'سبحان الله وبحمده.',
        'ku': 'پاکی و سوپاس بۆ خوا.',
      },
      repeatCount: 100,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'e10',
      category: AdhkarCategory.evening,
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      translations: {
        'en':
            'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, All-Knowing.',
        'ar':
            'باسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.',
        'ku':
            'بە ناوی ئەو خوایە کە لەگەڵ ناوی ئەو هیچ شتێک لە زەوی و ئاسمان زیان ناگەیەنێت، و ئەو بیستەر و زانایە.',
      },
      repeatCount: 3,
      reference: 'Abu Dawud, Tirmidhi',
    ),

    // ── After prayer ─────────────────────────────────────────
    AdhkarEntry(
      id: 'a1',
      category: AdhkarCategory.afterPrayer,
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      translations: {
        'en': 'I seek forgiveness from Allah.',
        'ar': 'أستغفر الله.',
        'ku': 'داوای لێخۆشبوون لە خوا دەکەم.',
      },
      repeatCount: 3,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a2',
      category: AdhkarCategory.afterPrayer,
      arabic:
          'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
      translations: {
        'en':
            'O Allah, You are Peace and from You is peace. Blessed are You, O Owner of majesty and honor.',
        'ar':
            'اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام.',
        'ku':
            'خوایە تۆ ئاشتیت و ئاشتی لە تۆوەیە، بەرەکەتت هەیە ئەی خاوەنی شکۆ و ڕێز.',
      },
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a3',
      category: AdhkarCategory.afterPrayer,
      arabic:
          'لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
      translations: {
        'en':
            'There is no god but Allah alone… O Allah, none can withhold what You give, and none can give what You withhold, and the fortune of the fortunate avails nothing against You.',
        'ar':
            'لا إله إلا الله وحده… اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد.',
        'ku':
            'هیچ خوایەک نییە جگە لە خوای تاک… خوایە هیچ کەس ناتوانێت ئەوەی تۆ دەیدەیت ڕابگرێت، و هیچ کەس ناتوانێت ئەوەی تۆ دەینەدەیت بدات.',
      },
      reference: 'Bukhari, Muslim',
    ),
    AdhkarEntry(
      id: 'a4',
      category: AdhkarCategory.afterPrayer,
      arabic: 'سُبْحَانَ اللَّهِ',
      translations: {
        'en': 'Glory be to Allah.',
        'ar': 'سبحان الله.',
        'ku': 'پاکی بۆ خوا.',
      },
      repeatCount: 33,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a5',
      category: AdhkarCategory.afterPrayer,
      arabic: 'الْحَمْدُ لِلَّهِ',
      translations: {
        'en': 'All praise is for Allah.',
        'ar': 'الحمد لله.',
        'ku': 'سوپاس بۆ خوا.',
      },
      repeatCount: 33,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a6',
      category: AdhkarCategory.afterPrayer,
      arabic: 'اللَّهُ أَكْبَرُ',
      translations: {
        'en': 'Allah is the Greatest.',
        'ar': 'الله أكبر.',
        'ku': 'خوا گەورەترە.',
      },
      repeatCount: 33,
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a7',
      category: AdhkarCategory.afterPrayer,
      arabic:
          'لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translations: {
        'en':
            'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He is over all things competent. (To complete 100 after the 33×3)',
        'ar':
            'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير. (تتمة المئة)',
        'ku':
            'هیچ خوایەک نییە جگە لە خوای تاک… (تەواوکردنی سەد)',
      },
      reference: 'Muslim',
    ),
    AdhkarEntry(
      id: 'a8',
      category: AdhkarCategory.afterPrayer,
      arabic:
          'اللَّهُ لَا إِلٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      translations: {
        'en': 'Ayat al-Kursi after each prayer.',
        'ar': 'آية الكرسي بعد كل صلاة.',
        'ku': 'ئایەتی کورسی دوای هەر نوێژێک.',
      },
      reference: 'Qur’an 2:255 · Nasa’i',
    ),
    AdhkarEntry(
      id: 'a9',
      category: AdhkarCategory.afterPrayer,
      arabic:
          'اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
      translations: {
        'en':
            'O Allah, help me to remember You, to thank You, and to worship You in the best way.',
        'ar': 'اللهم أعني على ذكرك وشكرك وحسن عبادتك.',
        'ku':
            'خوایە یارمەتیم بدە لەسەر یادی تۆ و سوپاسی تۆ و جوانترین پەرستن.',
      },
      reference: 'Abu Dawud, Nasa’i',
    ),
  ];
}

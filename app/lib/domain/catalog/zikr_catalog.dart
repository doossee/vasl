import '../models/zikr.dart';

const showDrafts = bool.fromEnvironment('VASL_SHOW_DRAFTS');

const _tahlil = {
  'uz': 'La ilaha illalloh',
  'uz_Cyrl': 'Ла илаҳа иллаллоҳ',
  'ru': 'Ля иляха илля-Ллах',
  'en': 'Lā ilāha illallāh',
};

const _astaghfirullah = {
  'uz': 'Astag‘firulloh',
  'uz_Cyrl': 'Астағфируллоҳ',
  'ru': 'Астагфируллах',
  'en': 'Astaghfirullāh',
};

const List<ZikrSequence> zikrCatalog = [
  ZikrSequence(
    id: 'after_prayer',
    name: {
      'uz': 'Namozdan keyin',
      'uz_Cyrl': 'Намоздан кейин',
      'ru': 'После намаза',
      'en': 'After prayer',
    },
    stages: [
      ZikrStage(
        target: 33,
        phrase: ZikrPhrase(
          id: 'subhanallah',
          arabic: 'سُبْحَانَ اللّٰهِ',
          translit: {
            'uz': 'Subhanalloh',
            'uz_Cyrl': 'Субҳаналлоҳ',
            'ru': 'Субханаллах',
            'en': 'Subḥān Allāh',
          },
          meaning: {
            'uz': 'Alloh har qanday nuqsondan pokdir.',
            'uz_Cyrl': 'Аллоҳ ҳар қандай нуқсондан покдир.',
            'ru': 'Пречист Аллах.',
            'en': 'Glory be to Allah.',
          },
          reviewed: false,
        ),
      ),
      ZikrStage(
        target: 33,
        phrase: ZikrPhrase(
          id: 'alhamdulillah',
          arabic: 'الْحَمْدُ لِلّٰهِ',
          translit: {
            'uz': 'Alhamdulillah',
            'uz_Cyrl': 'Алҳамдулиллаҳ',
            'ru': 'Альхамдулиллях',
            'en': 'Al-ḥamdu lillāh',
          },
          meaning: {
            'uz': 'Barcha hamd Allohga xosdir.',
            'uz_Cyrl': 'Барча ҳамд Аллоҳга хосдир.',
            'ru': 'Вся хвала принадлежит Аллаху.',
            'en': 'All praise belongs to Allah.',
          },
          reviewed: false,
        ),
      ),
      ZikrStage(
        target: 34,
        phrase: ZikrPhrase(
          id: 'allahu_akbar',
          arabic: 'اللّٰهُ أَكْبَرُ',
          translit: {
            'uz': 'Allohu akbar',
            'uz_Cyrl': 'Аллоҳу акбар',
            'ru': 'Аллаху акбар',
            'en': 'Allāhu akbar',
          },
          meaning: {
            'uz': 'Alloh eng buyukdir.',
            'uz_Cyrl': 'Аллоҳ энг буюкдир.',
            'ru': 'Аллах превыше всего.',
            'en': 'Allah is the Greatest.',
          },
          reviewed: false,
        ),
      ),
    ],
  ),
  ZikrSequence(
    id: 'la_ilaha_illallah',
    name: _tahlil,
    stages: [
      ZikrStage(
        target: 100,
        phrase: ZikrPhrase(
          id: 'la_ilaha_illallah',
          arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
          translit: _tahlil,
          meaning: {
            'uz': 'Allohdan o‘zga ibodatga loyiq zot yo‘q.',
            'uz_Cyrl': 'Аллоҳдан ўзга ибодатга лойиқ зот йўқ.',
            'ru': 'Нет никого, достойного поклонения, кроме Аллаха.',
            'en': 'None is worthy of worship except Allah.',
          },
          reviewed: false,
        ),
      ),
    ],
  ),
  ZikrSequence(
    id: 'astaghfirullah',
    name: _astaghfirullah,
    stages: [
      ZikrStage(
        target: 100,
        phrase: ZikrPhrase(
          id: 'astaghfirullah',
          arabic: 'أَسْتَغْفِرُ اللّٰهَ',
          translit: _astaghfirullah,
          meaning: {
            'uz': 'Allohdan mag‘firat so‘rayman.',
            'uz_Cyrl': 'Аллоҳдан мағфират сўрайман.',
            'ru': 'Я прошу у Аллаха прощения.',
            'en': 'I ask Allah for forgiveness.',
          },
          reviewed: false,
        ),
      ),
    ],
  ),
];

bool isSequenceVisible(ZikrSequence sequence, {required bool showDrafts}) =>
    showDrafts || sequence.stages.every((stage) => stage.phrase.reviewed);

List<ZikrSequence> visibleCatalog({required bool showDrafts}) {
  if (showDrafts) return zikrCatalog;
  return [
    for (final sequence in zikrCatalog)
      if (isSequenceVisible(sequence, showDrafts: showDrafts)) sequence,
  ];
}

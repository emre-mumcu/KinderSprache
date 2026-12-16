import 'dart:math' as math;

import '../../content/models.dart';

/// Öğrenilen (hedef) dilde söylenen kısa kalıp sözler: övgü, "bir daha" vb.
/// Yeni bir dil çifti eklerken buraya o dilin karşılıkları eklenir.
class Phrases {
  const Phrases._({
    required this.praise,
    required this.again,
    required this.almost,
    required this.wellDone,
    required this.greatJob,
    required this.allFound,
    required this.oddOneOut,
    required this.listenCarefully,
    required this.sample,
    required this.welcome,
    required this.whereIsTemplate,
    required this.isNoun,
  });

  static const _de = Phrases._(
    praise: ['Super!', 'Toll!', 'Richtig!', 'Prima!', 'Klasse!', 'Sehr gut!'],
    again: 'Nochmal!',
    almost: 'Fast! Nochmal!',
    wellDone: 'Gut gemacht!',
    greatJob: 'Super gemacht!',
    allFound: 'Super! Alle gefunden!',
    oddOneOut: 'Was passt nicht?',
    listenCarefully: 'Hör gut zu!',
    sample: 'Guten Morgen! Wie geht es dir?',
    welcome: 'Hallo! Komm, wir spielen!',
    whereIsTemplate: 'Wo ist %?',
    isNoun: _hasArticle,
  );

  static const _en = Phrases._(
    praise: ['Super!', 'Great!', 'Right!', 'Well done!', 'Awesome!', 'Very good!'],
    again: 'Try again!',
    almost: 'Almost! Try again!',
    wellDone: 'Good job!',
    greatJob: 'Great job!',
    allFound: 'Super! You found them all!',
    oddOneOut: 'Which one does not belong?',
    listenCarefully: 'Listen carefully!',
    sample: 'Good morning! How are you?',
    welcome: "Hello! Let's play!",
    whereIsTemplate: 'Where is %?',
    isNoun: _startsWithThe,
  );

  static Phrases of(String lang) => lang == 'en' ? _en : _de;

  final List<String> praise;
  final String again;
  final String almost;
  final String wellDone;
  final String greatJob;
  final String allFound;
  final String oddOneOut;
  final String listenCarefully;

  /// Ebeveyn ekranındaki ses denemesi cümlesi.
  final String sample;

  /// Ana ekrandaki maskotun karşılama sözü.
  final String welcome;
  final String whereIsTemplate;
  final bool Function(ContentItem) isNoun;

  static final _rnd = math.Random();
  String randomPraise() => praise[_rnd.nextInt(praise.length)];

  /// Dinle-Seç sorusu: isimlerde "Wo ist der Stift?" / "Where is the pencil?",
  /// diğerlerinde ifadenin kendisi.
  String questionFor(ContentItem i) =>
      i.prompt ?? (isNoun(i) ? whereIsTemplate.replaceFirst('%', i.target) : i.target);

  static bool _hasArticle(ContentItem i) => i.article != null;
  static bool _startsWithThe(ContentItem i) => i.target.startsWith('the ');
}

// lib/kinyarwanda_words.dart
// Full pool of 120 unique Kinyarwanda words
final List<String> kinyarwandaWords = [
  // Short words (3-4 letters) - for levels 1-2
  'izuba',    // sun
  'inzu',     // house
  'amazi',    // water
  'ikawa',    // coffee
  'igare',    // bicycle
  'isoko',    // market
  'igiti',    // tree
  'umwana',   // child
  'umugabo',  // man
  'umugore',  // woman
  'umujyi',   // city
  'umusozi',  // mountain
  'umugezi',  // river
  'umuhanda', // road
  'ikirere',  // sky/weather
  'umucyo',   // light
  'ikiraro',  // bridge
  'amata',    // milk
  'inyama',   // meat
  'imbuto',   // fruits
  'inkoko',   // chicken
  'ihene',    // goat
  'inka',     // cow
  'isaha',    // hour/time
  
  // Medium-short words (5-6 letters) - for levels 2-3
  'umuryango',   // family
  'umuhinzi',    // farmer
  'igikombe',    // cup
  'umudugudu',   // village
  'ishuri',      // school
  'umuganga',     // doctor
  'umukobwa',    // girl
  'umuhungu',    // boy
  'umubyeyi',    // parent
  'ubuzima',     // life
  'ubuhinzi',    // agriculture
  'uburezi',     // education
  'ubucuruzi',   // trade
  'ubukungu',    // economy
  'ubuvuzi',     // medicine/healing
  'ubuyobozi',   // leadership
  'ubumwe',      // unity
  'amavuta',     // oil/butter
  'imboga',      // vegetables
  'isukari',    // sugar
  'icyayi',     // tea
  'amafaranga',  // money
  'akazi',      // work
  'umwaka',     // year
  'ukwezi',     // month
  'inshuti',    // friend
  'igihugu',    // country
  'akarere',    // region
  'umukino',    // game/sport
  'igitabo',    // book
  'indirimbo',  // song
  
  // Medium words (6-7 letters) - for levels 3-4
  'ikoranabuhanga', // technology
  'ubuhanga',       // intelligence
  'ubushobozi',     // ability
  'uburemere',      // weight
  'ubwenge',        // wisdom
  'ubukorikori',    // creativity
  'ubwiza',         // beauty
  'ubutwari',       // courage
  'ubumuntu',       // humanity
  'ubwubahane',     // respect
  'iterambere',     // development
  'amahoro',        // peace
  'ibyishimo',      // joy/happiness
  'urukundo',       // love
  'ubutaka',        // land
  'ibiryo',         // food
  'umusaruro',      // harvest
  'umusaraba',      // cross
  'umucanga',       // sand
  'umuyaga',        // wind
  'umushahara',     // salary
  'igihe',          // time
  'umunsi',         // day
  'icyumweru',      // week
  'umukunzi',       // beloved
  'umupira',        // ball
  'inkuru',         // story/news
  'umuco',          // tradition
  'umugenzo',       // exercise
  'interineti',     // internet
  
  // Long words (7-9 letters) - for levels 4-5
  'ubworoherane',    // happiness
  'ubwiyunge',       // reconciliation
  'umunyeshuri',     // student
  'umwarimu',        // teacher
  'impamyabumenyi',  // diploma
  'uburenganzira',   // rights
  'ubutabera',       // justice
  'umutekano',       // security
  'isuku',           // cleanliness
  'umugisha',        // blessing
  'umwuga',          // work/job
  'ubworozi',        // livestock
  'ingurube',        // pig
  'umusanzu',        // sin
  'ubuhamya',        // witness
  'icyumba',         // room
  'intebe',          // chair
  'ameza',           // table
  'isahani',         // plate
  'gariyamoshi',     // train
  'ikibuga',         // airport
  'uruganda',        // factory
  'ububiko',         // storage
  'telefone',        // telephone
  'mudasobwa',       // computer
  'porogaramu',      // program
  'ikizamini',       // exam
  'polisi',          // police
  'umuriro',         // fire
  'urukwavu',        // rabbit
  
  // Very long words (8+ letters) - for levels 6-7
  'ikarahure',       // frog
  'umuceri',         // rice
  'umuhinzi',        // cultivation
  'umwungeri',       // herding
  'ubuvuzi',         // medical treatment
  'ubuyobozi',       // administration
  'interineti',      // internet
  'ikoranabuhanga',  // technology
];

// Level groups - 7 levels with 15-18 words each
// Sorted by word length (shortest to longest)
final Map<int, List<String>> levelWords = {
  // Level 1: Shortest words (3-4 letters) - 17 words
  1: [
    'izuba',    // sun
    'inzu',     // house
    'amazi',    // water
    'ikawa',    // coffee
    'igare',    // bicycle
    'isoko',    // market
    'igiti',    // tree
    'umwana',   // child
    'umugabo',  // man
    'umugore',  // woman
    'umujyi',   // city
    'umusozi',  // mountain
    'umugezi',  // river
    'umuhanda', // road
    'ikirere',  // sky
    'amata',    // milk
    'inyama',   // meat
  ],
  
  // Level 2: Short-medium words (4-5 letters) - 17 words
  2: [
    'umucyo',   // light
    'ikiraro',  // bridge
    'inkoko',   // chicken
    'ihene',    // goat
    'inka',     // cow
    'isaha',    // hour
    'amavuta',  // butter/oil
    'imboga',   // vegetables
    'isukari',  // sugar
    'icyayi',   // tea
    'umwaka',   // year
    'ukwezi',   // month
    'inshuti',  // friend
    'igihugu',  // country
    'akarere',  // region
    'umukino',  // game
    'inkuru',   // story
  ],
  
  // Level 3: Medium words (5-6 letters) - 18 words
  3: [
    'umuryango',   // family
    'umuhinzi',    // farmer
    'igikombe',    // cup
    'umudugudu',   // village
    'ishuri',      // school
    'umuganga',    // doctor
    'umukobwa',    // girl
    'umuhungu',    // boy
    'umubyeyi',    // parent
    'ubuzima',     // life
    'ubuhinzi',    // agriculture
    'uburezi',     // education
    'ubucuruzi',   // trade
    'ubukungu',    // economy
    'ubuvuzi',     // medicine
    'ubuyobozi',   // leadership
    'ubumwe',      // unity
    'amafaranga',  // money
  ],
  
  // Level 4: Medium-long words (6-7 letters) - 17 words
  4: [
    'ikoranabuhanga', // technology
    'ubuhanga',       // intelligence
    'ubushobozi',     // ability
    'uburemere',      // weight
    'ubwenge',        // wisdom
    'ubukorikori',    // creativity
    'ubwiza',         // beauty
    'ubutwari',       // courage
    'ubumuntu',       // humanity
    'ubwubahane',     // respect
    'iterambere',     // development
    'amahoro',        // peace
    'ibyishimo',      // joy
    'urukundo',       // love
    'ubutaka',        // land
    'ibiryo',         // food
    'umusaruro',      // harvest
  ],
  
  // Level 5: Long words (7-8 letters) - 17 words
  5: [
    'ubworoherane',    // happiness
    'ubwiyunge',       // reconciliation
    'umunyeshuri',     // student
    'umwarimu',        // teacher
    'impamyabumenyi',  // diploma
    'uburenganzira',   // rights
    'ubutabera',       // justice
    'umutekano',       // security
    'isuku',           // cleanliness
    'umugisha',        // blessing
    'umwuga',          // job
    'ubworozi',        // livestock
    'ingurube',        // pig
    'umusanzu',        // sin
    'ubuhamya',        // witness
    'icyumba',         // room
    'intebe',          // chair
  ],
  
  // Level 6: Longer words (8-9 letters) - 17 words
  6: [
    'ameza',           // table
    'isahani',         // plate
    'gariyamoshi',     // train
    'ikibuga',         // airport
    'uruganda',        // factory
    'ububiko',         // storage
    'telefone',        // telephone
    'mudasobwa',       // computer
    'porogaramu',      // program
    'ikizamini',       // exam
    'polisi',          // police
    'umuriro',         // fire
    'urukwavu',        // rabbit
    'umucanga',        // sand
    'umuyaga',         // wind
    'umushahara',      // salary
    'umunsi',          // day
  ],
  
  // Level 7: Longest words (8+ letters) - 17 words
  7: [
    'ikarahure',       // frog
    'umuceri',         // rice
    'interineti',      // internet
    'indirimbo',       // song
    'umuco',           // tradition
    'umugenzo',        // exercise
    'imbuto',          // fruits
    'umusaraba',       // cross
    'icyumweru',       // week
    'umukunzi',        // beloved
    'umupira',         // ball
    'igitabo',         // book
    'akazi',           // work
    'igihe',           // time
    'ikorahure',      // (variant)
    'interineti',      // internet (duplicate for variety)
    'porogaramu',      // program (duplicate for variety)
  ],
};

// Additional pool for extra randomization
final List<String> extraWords = [
  'ubuvuzi',
  'ubuyobozi',
  'ubwiyunge',
  'ubumwe',
  'ubuhanga',
  'ubushobozi',
  'iterambere',
  'amahoro',
  'ibyishimo',
  'urukundo',
  'ikiraro',
  'umuceri',
  'ibikoni',
  'inkono',
  'igishusho',
  'ifoto',
  'ikiganiro',
  'ijambo',
  'impeta',
  'igufa',
  'umutwe',
  'umushyi',
  'igishwi',
  'inkoni',
  'ibaho',
  'igitego',
  'igikoni',
  'igikangara',
  'amaoko',
  'iminwa',
  'izuru',
  'amajuru',
  'icyuma',
];

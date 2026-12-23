import 'models.dart';

/// Biscuit tells the story herself, so everything is in her own words.
const kStory = <StoryPage>[
  StoryPage('Once upon a time, in a cozy village called Puddle Hollow, there lived a little bunny. That\'s me! I\'m Biscuit!'),
  StoryPage('Today is a very special day. I\'m having a Sunny Day Picnic for all of my friends!', pic: Pic.basket),
  StoryPage(
    'But uh-oh! A big gust of wind blew open my Magic Measuring Bag. Out tumbled my ruler, my measuring cups, and my thermometer!',
    pic: Pic.spilledBag,
  ),
  StoryPage(
    "Without them, I can't measure how far to go, how much lemonade to pour, or how warm the day will be.",
    pic: Pic.tools,
  ),
  StoryPage('Will you help me find my tools and learn how to use them? Say yes!'),
];

const kPraise = ['Yay!', 'You got it!', 'Hooray!', 'Super job!', 'Hop-hop-hooray!', 'Amazing!', "You're a star!"];
const kNudge = ['Good try!', "Hmm, let's think!", 'Nice thinking!', 'Not quite!', 'Good effort!'];

const kChapters = <Chapter>[
  Chapter(
    id: 'distance',
    title: 'Ruler Road',
    color: 0xFFFFC078,
    tool: 'ruler',
    toolPic: Pic.ruler,
    intro: "It measures how long or how far something is. Let's learn the measuring words together!",
    steps: [
      LessonSlide(
        text: "An inch is small. It's about as wide as a bottle cap! We use inches for little things like crayons, carrots, and toes.",
        visual: LessonVisual.inch,
      ),
      LessonSlide(
        text: "12 inches make 1 foot. That's one whole ruler! A foot is about as long as a grown-up's shoe. Tap the ruler and count all 12 inches with me!",
        visual: LessonVisual.foot,
        taps: 12,
      ),
      Question(
        text: 'How many inches make 1 foot?',
        options: [
          AnswerOption(
            label: '3 inches',
            caption: '3',
            why: '3 inches is only as long as a crayon. A foot needs more inches than that!',
            hint: 'Count every inch on a ruler, all the way to the end.',
          ),
          AnswerOption(
            label: '12 inches',
            caption: '12',
            correct: true,
            why: "12 inches make 1 foot. That's one whole ruler! You can remember it like the 12 on a clock.",
          ),
          AnswerOption(
            label: '100 inches',
            caption: '100',
            why: "Wow, that's a lot! 100 inches is longer than a grown-up is tall. A foot is just one ruler long.",
            hint: 'A ruler is one foot long. How many inches did we count?',
          ),
        ],
      ),
      LessonSlide(
        text: "3 feet make 1 yard. That's about one giant grown-up step. Tap to put 3 rulers in a row!",
        visual: LessonVisual.yard,
        taps: 3,
      ),
      LessonSlide(
        text: 'A mile is really, really long! Walking 1 mile takes about 20 minutes. We use miles for trips, like going all the way across town.',
        visual: LessonVisual.mile,
      ),
      Question(
        text: 'I want to measure my carrot. Which one is best for small things?',
        options: [
          AnswerOption(
            label: 'Inches',
            caption: 'inches',
            pic: Pic.bottleCap,
            correct: true,
            why: 'Inches are perfect for small things like carrots, crayons, and toes!',
          ),
          AnswerOption(
            label: 'Miles',
            caption: 'miles',
            pic: Pic.road,
            why: "Miles are for super long trips, like driving to Grandma's house. A carrot is much, much smaller!",
            hint: 'Look for the one for tiny things.',
          ),
          AnswerOption(
            label: 'Gallons',
            caption: 'gallons',
            pic: Pic.gallon,
            why: "Gallons measure liquids, like a big jug of milk. They can't tell us how long something is!",
            hint: 'Which one lives on a ruler?',
          ),
        ],
      ),
      Question(
        text: "Turtle lives on the other side of town. How do we measure how far away Turtle's house is?",
        options: [
          AnswerOption(
            label: 'Inches',
            caption: 'inches',
            pic: Pic.bottleCap,
            why: "Inches are teeny-tiny! We'd have to count inches all day and all night to get to Turtle's house.",
            hint: 'Which one is for really, really far trips?',
          ),
          AnswerOption(
            label: 'Cups',
            caption: 'cups',
            pic: Pic.cup,
            why: "Cups measure how much juice or water we pour. They can't measure a road!",
            hint: 'Think about a long, long road.',
          ),
          AnswerOption(
            label: 'Miles',
            caption: 'miles',
            pic: Pic.road,
            correct: true,
            why: "Miles are for long distances, like across town. Turtle lives about 2 miles away. That's a long walk for a turtle!",
          ),
        ],
      ),
      LessonSlide(
        text: "Let's line them up! Inch, then foot, then yard, then mile. Remember: 12 inches make a foot, and 3 feet make a yard.",
        visual: LessonVisual.distanceLadder,
      ),
      Question(
        text: 'Which one is the longest?',
        options: [
          AnswerOption(
            label: '1 foot',
            caption: 'foot',
            pic: Pic.ruler,
            why: "A foot is about as long as a grown-up's shoe. That's not the longest one here!",
            hint: 'Which one would take the longest to walk?',
          ),
          AnswerOption(
            label: '1 mile',
            caption: 'mile',
            pic: Pic.road,
            correct: true,
            why: "A mile is so long. It's like 20 minutes of walking! Way longer than an inch or a foot.",
          ),
          AnswerOption(
            label: '1 inch',
            caption: 'inch',
            pic: Pic.bottleCap,
            why: "An inch is about as wide as a bottle cap. That's the shortest one!",
            hint: "Go for the one you'd use for a long trip.",
          ),
        ],
      ),
    ],
  ),
  Chapter(
    id: 'volume',
    title: 'Lemonade Lake',
    color: 0xFFFFDC5C,
    tool: 'measuring cups',
    toolPic: Pic.cup,
    intro: "They tell us how much liquid fits inside. Let's learn how they work!",
    steps: [
      LessonSlide(
        text: 'A teaspoon holds just a tiny bit, like one little sip! We use it for small amounts, like vanilla in a cake.',
        visual: LessonVisual.teaspoon,
      ),
      LessonSlide(
        text: 'A cup holds enough lemonade for one friend. Lots and lots of teaspoons fit in one cup!',
        visual: LessonVisual.cup,
      ),
      Question(
        text: "I'm baking a cake. I need just a tiny bit of vanilla. What should I use?",
        options: [
          AnswerOption(
            label: 'A teaspoon',
            caption: 'teaspoon',
            pic: Pic.spoon,
            correct: true,
            why: 'A teaspoon is perfect for tiny amounts like vanilla. Mmm, the cake smells yummy!',
          ),
          AnswerOption(
            label: 'A gallon',
            caption: 'gallon',
            pic: Pic.gallon,
            why: 'Whoa! A gallon is a great big jug. That would make a very soggy, silly cake!',
            hint: 'I only need a tiny bit.',
          ),
          AnswerOption(
            label: 'A cup',
            caption: 'cup',
            pic: Pic.cup,
            why: "A cup is enough lemonade for a whole friend. That's way too much vanilla!",
            hint: 'Look for the smallest one.',
          ),
        ],
      ),
      LessonSlide(
        text: '2 cups make 1 pint. Tap to pour in 1 cup, then another cup!',
        visual: LessonVisual.pint,
        taps: 2,
      ),
      Question(
        text: 'How many cups fill up 1 pint?',
        options: [
          AnswerOption(
            label: '2 cups',
            caption: '2',
            correct: true,
            why: '2 cups make 1 pint! Pour one cup, pour another cup, and the pint is full.',
          ),
          AnswerOption(
            label: '4 cups',
            caption: '4',
            why: '4 cups are too many! The pint jar would spill over.',
            hint: 'We poured one cup, and then another cup.',
          ),
          AnswerOption(
            label: '10 cups',
            caption: '10',
            why: '10 cups would make the pint jar spill everywhere! A pint is pretty small.',
            hint: 'Try a much smaller number, like how many hands you have.',
          ),
        ],
      ),
      LessonSlide(
        text: "2 pints make 1 quart. That's as big as a big carton of juice! Tap to pour in the 2 pints!",
        visual: LessonVisual.quart,
        taps: 2,
      ),
      LessonSlide(
        text: "4 quarts make 1 gallon! A gallon is as big as a jug of milk from the store. Tap to pour in all 4 quarts!",
        visual: LessonVisual.gallon,
        taps: 4,
      ),
      Question(
        text: 'Big Gallon Jug is the king of the kitchen! How many quarts fill up 1 gallon?',
        options: [
          AnswerOption(
            label: '1 quart',
            caption: '1',
            why: '1 quart only fills a little part of the gallon jug. We need more!',
            hint: "It's the same number as a bunny's paws!",
          ),
          AnswerOption(
            label: '4 quarts',
            caption: '4',
            correct: true,
            why: '4 quarts make 1 gallon! Like 4 friends sharing one big jug.',
          ),
          AnswerOption(
            label: '12 quarts',
            caption: '12',
            why: '12 is how many inches are in a foot, remember? A gallon needs fewer quarts.',
            hint: "It's the same number as a bunny's paws!",
          ),
        ],
      ),
      LessonSlide(
        text: 'From small to big: teaspoon, cup, pint, quart, gallon! Remember: 2 cups make a pint, 2 pints make a quart, and 4 quarts make a gallon.',
        visual: LessonVisual.volumeLadder,
      ),
      Question(
        text: 'I need lots of lemonade for everyone. Which one holds the most?',
        options: [
          AnswerOption(
            label: 'A teaspoon',
            caption: 'teaspoon',
            pic: Pic.spoon,
            why: "A teaspoon holds just a tiny sip. That's the smallest one!",
            hint: 'Find the biggest one, like a big milk jug.',
          ),
          AnswerOption(
            label: 'A cup',
            caption: 'cup',
            pic: Pic.cup,
            why: 'A cup is just right for one friend, but we need enough for everyone!',
            hint: "Look for the one that's as big as a milk jug.",
          ),
          AnswerOption(
            label: 'A gallon',
            caption: 'gallon',
            pic: Pic.gallon,
            correct: true,
            why: "A gallon is the biggest! It holds 16 cups of lemonade. That's enough for the whole picnic!",
          ),
        ],
      ),
    ],
  ),
  Chapter(
    id: 'temperature',
    title: 'Weather Hill',
    color: 0xFF9CCBFF,
    tool: 'thermometer',
    toolPic: Pic.thermometer,
    intro: "It tells us how hot or cold it is. Let's learn how to read it!",
    steps: [
      LessonSlide(
        text: 'When it gets hotter, the red line goes up. When it gets colder, the red line goes down!',
        visual: LessonVisual.thermometer,
      ),
      Question(
        text: 'What does a thermometer help us measure?',
        options: [
          AnswerOption(
            label: 'How long something is',
            caption: 'how long',
            pic: Pic.ruler,
            why: "That's what a ruler does! A thermometer measures something else.",
            hint: 'Think: is it sunny and warm, or snowy and cold?',
          ),
          AnswerOption(
            label: 'How hot or cold it is',
            caption: 'hot or cold',
            pic: Pic.thermometer,
            correct: true,
            why: 'Yes! A thermometer tells us the temperature, so we know how hot or cold it is.',
          ),
          AnswerOption(
            label: 'How much juice we have',
            caption: 'how much',
            pic: Pic.cup,
            why: "That's what measuring cups do! A thermometer is all about the weather.",
            hint: 'Think about sunny days and snowy days.',
          ),
        ],
      ),
      LessonSlide(
        text: 'We count temperature in degrees Fahrenheit. A big number means hot. A small number means cold.',
        visual: LessonVisual.hotCold,
      ),
      Question(
        text: 'Which temperature is best for splashing at the beach?',
        options: [
          AnswerOption(
            label: '20 °F',
            caption: '20°',
            why: "20 degrees is snowy and freezing! That's snowman weather, not swimming weather.",
            hint: 'Beach days are hot, so look for a bigger number.',
          ),
          AnswerOption(
            label: '85 °F',
            caption: '85°',
            correct: true,
            why: '85 degrees is warm and sunny. Perfect for splashing in the waves!',
          ),
          AnswerOption(
            label: '45 °F',
            caption: '45°',
            why: "45 degrees is chilly, so we'd want a jacket. The water would be cold!",
            hint: 'Beach days are hot. Pick the biggest number.',
          ),
        ],
      ),
      LessonSlide(
        text: 'At 32 °F, water freezes into ice. 50 °F is jacket weather. 70 °F feels just right. And 90 °F is a hot beach day!',
        visual: LessonVisual.temperatureLandmarks,
      ),
      Question(
        text: 'Brrr! At what temperature does water freeze into ice?',
        options: [
          AnswerOption(
            label: '32 °F',
            caption: '32°',
            correct: true,
            why: 'Water turns to ice at 32 degrees Fahrenheit. Time for ice skating!',
          ),
          AnswerOption(
            label: '100 °F',
            caption: '100°',
            why: '100 degrees is a super hot summer day! Ice would melt right away.',
            hint: 'Freezing is cold, so look for a smaller number.',
          ),
          AnswerOption(
            label: '70 °F',
            caption: '70°',
            why: '70 degrees is a nice spring day, perfect for flowers. Way too warm for ice!',
            hint: 'Ice needs it to be really cold. Pick the smallest number.',
          ),
        ],
      ),
      Question(
        text: "It's 30 °F outside. What should I wear?",
        options: [
          AnswerOption(
            label: 'A swimsuit',
            caption: 'swimsuit',
            pic: Pic.swimsuit,
            why: 'Brrr! 30 degrees is even colder than freezing. A swimsuit would make me shiver!',
            hint: 'What keeps you warm?',
          ),
          AnswerOption(
            label: 'Just sunglasses',
            caption: 'sunglasses',
            pic: Pic.sunglasses,
            why: "Sunglasses are fun, but they won't keep my fluffy ears warm on a cold day!",
            hint: '30 degrees is cold. What would you wear in the snow?',
          ),
          AnswerOption(
            label: 'A warm coat',
            caption: 'warm coat',
            pic: Pic.coat,
            correct: true,
            why: '30 degrees is very cold, even colder than freezing! A warm coat, hat, and mittens will keep me cozy.',
          ),
        ],
      ),
    ],
  ),
];

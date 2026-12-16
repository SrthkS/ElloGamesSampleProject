import 'models.dart';

const kStory = <StoryPage>[
  StoryPage(
    emoji: '🏡🌼',
    text: 'Once upon a time, in a cozy village called **Puddle Hollow**, there lived a little bunny named **Biscuit**.',
  ),
  StoryPage(
    emoji: '🧺🍓',
    text: 'Today is a very special day. Biscuit is throwing a **Sunny Day Picnic** for all of her friends!',
  ),
  StoryPage(
    emoji: '🎒💨',
    text: "But uh-oh! A big gust of wind blew open Biscuit's **Magic Measuring Bag**. Out tumbled her ruler, her measuring cups, and her thermometer!",
  ),
  StoryPage(
    emoji: '📏🥛🌡️',
    text: "Without them, Biscuit can't measure how **far** to go, how much **lemonade** to pour, or how **warm** the day will be.",
  ),
  StoryPage(
    emoji: '🐰💛',
    text: 'Will you help Biscuit find her tools and learn how to use them? Then the picnic can begin!',
  ),
];

const kPraise = ['Yay!', 'You got it!', 'Hooray!', 'Super job!', 'Hop-hop-hooray!', 'Amazing!', "You're a star!"];
const kNudge = ['Good try!', 'Ooh, close!', 'Nice thinking!', 'Almost!', "Let's try again!"];

const kChapters = <Chapter>[
  Chapter(
    id: 'distance',
    title: 'Ruler Road',
    subtitle: 'How long? How far?',
    emoji: '📏',
    color: 0xFFFFE3B8,
    tool: 'ruler',
    intro: "Here's my **ruler**! It measures how **long** or how **far** something is. Let's learn the measuring words together!",
    lesson: [
      LessonSlide(
        title: 'The Inch',
        text: "An **inch** is small. It's about as long as a **ladybug**! We use inches for little things like crayons, carrots, and toes.",
        visual: LessonVisual.inch,
      ),
      LessonSlide(
        title: 'The Foot',
        text: "Count the inches on a ruler: 1, 2, 3, all the way to **12**! **12 inches make 1 foot.** A foot is about as long as a grown-up's shoe.",
        visual: LessonVisual.foot,
      ),
      LessonSlide(
        title: 'The Yard',
        text: "Put **3 rulers** in a row and you get a **yard**! **3 feet make 1 yard.** That's about one giant grown-up step.",
        visual: LessonVisual.yard,
      ),
      LessonSlide(
        title: 'The Mile',
        text: 'A **mile** is really, really long! Walking 1 mile takes about **20 minutes**. We use miles for trips, like going all the way across town.',
        visual: LessonVisual.mile,
      ),
      LessonSlide(
        title: 'Small to Big',
        text: "Let's line them up! **Inch**, then **foot**, then **yard**, then **mile**. Remember: **12 inches** make a foot, and **3 feet** make a yard.",
        visual: LessonVisual.distanceLadder,
      ),
    ],
    questions: [
      Question(
        art: '🥕',
        text: 'Biscuit wants to measure her carrot. Which unit is best for small things?',
        options: [
          AnswerOption(label: 'Inches', emoji: '📏', correct: true, why: 'Inches are perfect for small things like carrots, crayons, and toes!'),
          AnswerOption(
            label: 'Miles',
            emoji: '🛣️',
            why: "Miles are for super long trips, like driving to Grandma's house. A carrot is much, much smaller!",
            hint: 'Look for the unit for TINY things.',
          ),
          AnswerOption(
            label: 'Gallons',
            emoji: '🥛',
            why: "Gallons measure liquids, like a big jug of milk. They can't tell us how long something is!",
            hint: 'Which one lives on a ruler?',
          ),
        ],
      ),
      Question(
        art: '📏🦶',
        text: 'Biscuit lines up her inches. How many inches make 1 foot?',
        options: [
          AnswerOption(
            label: '3 inches',
            emoji: '3️⃣',
            why: "3 is a great number, but it's how many FEET make a yard. A foot needs more inches than that!",
            hint: 'Count every inch on a ruler, from 1 all the way to the end.',
          ),
          AnswerOption(
            label: '12 inches',
            emoji: '🕛',
            correct: true,
            why: "12 inches make 1 foot. That's one whole ruler! You can remember it like the 12 on a clock.",
          ),
          AnswerOption(
            label: '100 inches',
            emoji: '💯',
            why: "Wow, that's a lot! 100 inches is longer than a grown-up is tall. A foot is just one ruler long.",
            hint: 'A ruler is one foot long. How many inches are on it?',
          ),
        ],
      ),
      Question(
        art: '🐢🏞️',
        text: "Turtle lives on the other side of town. How do we measure how far away Turtle's house is?",
        options: [
          AnswerOption(
            label: 'Inches',
            emoji: '🐛',
            why: "Inches are teeny-tiny! We'd have to count inches all day and all night to get to Turtle's house.",
            hint: 'Which unit is for really, REALLY far trips?',
          ),
          AnswerOption(
            label: 'Cups',
            emoji: '☕',
            why: "Cups measure how much juice or water we pour. They can't measure a road!",
            hint: 'Think about a long, long road.',
          ),
          AnswerOption(
            label: 'Miles',
            emoji: '🛣️',
            correct: true,
            why: "Miles are for long distances, like across town. Turtle lives about 2 miles away. That's a long walk for a turtle!",
          ),
        ],
      ),
      Question(
        art: '🧺📐',
        text: 'Which one is the LONGEST?',
        options: [
          AnswerOption(
            label: '1 foot',
            emoji: '🦶',
            why: "A foot is about as long as a grown-up's shoe. That's not the longest one here!",
            hint: 'Which one would take the longest to walk?',
          ),
          AnswerOption(
            label: '1 mile',
            emoji: '🛣️',
            correct: true,
            why: "A mile is SO long. It's like 20 minutes of walking! Way longer than an inch or a foot.",
          ),
          AnswerOption(
            label: '1 inch',
            emoji: '🐞',
            why: "An inch is about as long as a ladybug. That's the shortest one!",
            hint: "Go for the one you'd use for a long trip.",
          ),
        ],
      ),
    ],
  ),
  Chapter(
    id: 'volume',
    title: 'Lemonade Lake',
    subtitle: 'How much can it hold?',
    emoji: '🍋',
    color: 0xFFFFF4B0,
    tool: 'measuring cups',
    intro: "Here are my **measuring cups and spoons**! They tell us **how much** liquid fits inside. Let's learn how they work!",
    lesson: [
      LessonSlide(
        title: 'The Teaspoon',
        text: 'A **teaspoon** holds just a tiny bit, like one little sip! We use it for small amounts, like vanilla in a cake.',
        visual: LessonVisual.teaspoon,
      ),
      LessonSlide(
        title: 'The Cup',
        text: 'A **cup** holds enough lemonade for **one friend**. Lots and lots of teaspoons fit in one cup!',
        visual: LessonVisual.cup,
      ),
      LessonSlide(
        title: 'The Pint',
        text: 'Pour 1 cup, then another cup. Now the jar is full! **2 cups make 1 pint.**',
        visual: LessonVisual.pint,
      ),
      LessonSlide(
        title: 'The Quart',
        text: "Pour 2 pints into a carton. **2 pints make 1 quart.** That's as big as a big carton of juice!",
        visual: LessonVisual.quart,
      ),
      LessonSlide(
        title: 'The Gallon',
        text: "**4 quarts make 1 gallon!** A gallon is as big as a jug of milk from the store. It's the biggest one!",
        visual: LessonVisual.gallon,
      ),
      LessonSlide(
        title: 'Small to Big',
        text: 'From small to big: **teaspoon, cup, pint, quart, gallon!** Remember: **2 cups** make a pint, **2 pints** make a quart, and **4 quarts** make a gallon.',
        visual: LessonVisual.volumeLadder,
      ),
    ],
    questions: [
      Question(
        art: '🍋🫙',
        text: 'Biscuit needs lots of lemonade for everyone. Which container holds the MOST?',
        options: [
          AnswerOption(
            label: 'A teaspoon',
            emoji: '🥄',
            why: "A teaspoon holds just a tiny sip. That's the smallest one!",
            hint: 'Find the biggest container, like a big milk jug.',
          ),
          AnswerOption(
            label: 'A cup',
            emoji: '☕',
            why: 'A cup is just right for one friend, but we need enough for EVERYONE!',
            hint: "Look for the one that's as big as a milk jug.",
          ),
          AnswerOption(
            label: 'A gallon',
            emoji: '🥛',
            correct: true,
            why: "A gallon is the biggest! It holds 16 cups of lemonade. That's enough for the whole picnic!",
          ),
        ],
      ),
      Question(
        art: '🎂🍦',
        text: 'Biscuit is baking a cake. She needs just a tiny bit of vanilla. What should she use?',
        options: [
          AnswerOption(
            label: 'A teaspoon',
            emoji: '🥄',
            correct: true,
            why: 'A teaspoon is perfect for tiny amounts like vanilla. Mmm, the cake smells yummy!',
          ),
          AnswerOption(
            label: 'A gallon',
            emoji: '🥛',
            why: 'Whoa! A whole gallon of vanilla would make a very soggy, silly cake!',
            hint: 'She only needs a TINY bit.',
          ),
          AnswerOption(
            label: 'A quart',
            emoji: '🧃',
            why: "A quart is like a big juice box. That's way too much vanilla for one cake!",
            hint: 'Look for the smallest one.',
          ),
        ],
      ),
      Question(
        art: '☕☕➡️🍶',
        text: 'Biscuit pours cups into a pint jar. How many cups fill up 1 pint?',
        options: [
          AnswerOption(
            label: '2 cups',
            emoji: '✌️',
            correct: true,
            why: '2 cups make 1 pint! Pour one cup, pour another cup, and the pint is full.',
          ),
          AnswerOption(
            label: '4 cups',
            emoji: '🍀',
            why: '4 cups fill a bigger jar called a quart. A pint is smaller, just half as much!',
            hint: "A pint is half of a quart. What's half of 4?",
          ),
          AnswerOption(
            label: '10 cups',
            emoji: '🔟',
            why: '10 cups would make the pint jar spill everywhere! A pint is pretty small.',
            hint: 'Try a much smaller number, like how many hands you have.',
          ),
        ],
      ),
      Question(
        art: '🧃🧃🧃🧃➡️🥛',
        text: 'Big Gallon Jug is the king of the kitchen! How many quarts fill up 1 gallon?',
        options: [
          AnswerOption(
            label: '1 quart',
            emoji: '1️⃣',
            why: '1 quart only fills a little part of the gallon jug. We need more!',
            hint: 'Count the juice boxes in the picture!',
          ),
          AnswerOption(label: '4 quarts', emoji: '🍀', correct: true, why: '4 quarts make 1 gallon! Like 4 friends sharing one big jug.'),
          AnswerOption(
            label: '12 quarts',
            emoji: '🕛',
            why: '12 is how many inches are in a foot, remember? A gallon needs fewer quarts.',
            hint: 'Count the juice boxes in the picture!',
          ),
        ],
      ),
    ],
  ),
  Chapter(
    id: 'temperature',
    title: 'Weather Hill',
    subtitle: 'How hot? How cold?',
    emoji: '🌡️',
    color: 0xFFD9ECFF,
    tool: 'thermometer',
    intro: "And here's my **thermometer**! It tells us how **hot** or **cold** it is. Let's learn how to read it!",
    lesson: [
      LessonSlide(
        title: 'The Thermometer',
        text: 'A **thermometer** tells us how hot or cold it is. When it gets **hotter**, the red line goes **up**. When it gets **colder**, the red line goes **down**!',
        visual: LessonVisual.thermometer,
      ),
      LessonSlide(
        title: 'Degrees Fahrenheit',
        text: 'We count temperature in **degrees Fahrenheit**. We write it like this: **°F**. A **big number** means hot. A **small number** means cold.',
        visual: LessonVisual.hotCold,
      ),
      LessonSlide(
        title: 'Numbers to Remember',
        text: 'At **32 °F**, water freezes into ice. **50 °F** is jacket weather. **70 °F** feels just right. And **90 °F** is a hot beach day!',
        visual: LessonVisual.temperatureLandmarks,
      ),
    ],
    questions: [
      Question(
        art: '🌡️❓',
        text: 'What does a thermometer help us measure?',
        options: [
          AnswerOption(
            label: 'How long something is',
            emoji: '📏',
            why: "That's what a ruler does! A thermometer measures something else.",
            hint: 'Think: is it sunny and warm, or snowy and cold?',
          ),
          AnswerOption(
            label: 'How hot or cold it is',
            emoji: '☀️',
            correct: true,
            why: 'Yes! A thermometer tells us the temperature, so we know how hot or cold it is.',
          ),
          AnswerOption(
            label: 'How much juice we have',
            emoji: '🧃',
            why: "That's what measuring cups do! A thermometer is all about the weather.",
            hint: 'Think about sunny days and snowy days.',
          ),
        ],
      ),
      Question(
        art: '💧➡️🧊',
        text: 'Brrr! At what temperature does water freeze into ice?',
        options: [
          AnswerOption(label: '32 °F', emoji: '🧊', correct: true, why: 'Water turns to ice at 32 degrees Fahrenheit. Time for ice skating!'),
          AnswerOption(
            label: '100 °F',
            emoji: '🔥',
            why: '100 degrees is a super HOT summer day! Ice would melt right away.',
            hint: 'Freezing is cold, so look for a smaller number.',
          ),
          AnswerOption(
            label: '70 °F',
            emoji: '🌷',
            why: '70 degrees is a nice spring day, perfect for flowers. Way too warm for ice!',
            hint: 'Ice needs it to be really cold. Pick the smallest number.',
          ),
        ],
      ),
      Question(
        art: '🏖️🌊',
        text: 'Which temperature is best for splashing at the beach?',
        options: [
          AnswerOption(
            label: '20 °F',
            emoji: '⛄',
            why: "20 degrees is snowy and freezing! That's snowman weather, not swimming weather.",
            hint: 'Beach days are HOT, so look for a bigger number.',
          ),
          AnswerOption(label: '85 °F', emoji: '😎', correct: true, why: '85 degrees is warm and sunny. Perfect for splashing in the waves!'),
          AnswerOption(
            label: '45 °F',
            emoji: '🧥',
            why: "45 degrees is chilly, so we'd want a jacket. The water would be cold!",
            hint: 'Beach days are HOT. Pick the biggest number.',
          ),
        ],
      ),
      Question(
        art: '🌡️❄️',
        text: 'The thermometer says 30 °F outside. What should Biscuit wear?',
        options: [
          AnswerOption(
            label: 'A swimsuit',
            emoji: '🩱',
            why: 'Brrr! 30 degrees is even colder than freezing. A swimsuit would make Biscuit shiver!',
            hint: '30 degrees is colder than ice! What keeps you warm?',
          ),
          AnswerOption(
            label: 'Just sunglasses',
            emoji: '🕶️',
            why: "Sunglasses are fun, but they won't keep Biscuit's fluffy ears warm on a cold day!",
            hint: '30 degrees is cold. What would you wear in the snow?',
          ),
          AnswerOption(
            label: 'A warm coat',
            emoji: '🧥',
            correct: true,
            why: '30 degrees is very cold, even colder than freezing! A warm coat, hat, and mittens will keep Biscuit cozy.',
          ),
        ],
      ),
    ],
  ),
];

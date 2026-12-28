# AQAD/J Widget

<img src="images/aqadSticker01.png" alt="AQAD/J mascot" width="200" align="right">

[![Code: MIT](https://img.shields.io/badge/Code-MIT-green.svg)](LICENSE)
[![Materials: CC BY-SA 4.0](https://img.shields.io/badge/Materials-CC%20BY--SA%204.0-blue.svg)](https://creativecommons.org/licenses/by-sa/4.0/)
[![Data: JSON](https://img.shields.io/badge/Data-JSON-lightgrey.svg)](aqad.json)
[![Build: jq](https://img.shields.io/badge/Build-jq-purple.svg)](https://jqlang.org/)
[![PDF: Vivliostyle](https://img.shields.io/badge/PDF-Vivliostyle-orange.svg)](https://vivliostyle.org/)

Last change: 2026/12/28-13:19:07.

An embeddable widget for A Quiz A Day / Japanese (AQAD/J).

Learn Japanese through short conversations, quizzes, and interesting notes.

Display a Japanese quiz on your own website by adding a single line of HTML.

Feel free to copy and paste the following code into your website.

## Usage

Insert the following line wherever you want the widget to appear on your webpage.

### Today's Quiz

```html
<script src="https://yamagen.github.io/aqad-widget/aqad.js"></script>
```

Displays today's Japanese quiz based on Japan Standard Time (JST).

If no quiz is available for today, the most recent available quiz is displayed.

### Random Quiz

```html
<script src="https://yamagen.github.io/aqad-widget/aqad.js" data-mode="random"></script>
```

Displays a randomly selected Japanese quiz each time the page is loaded.

Only quizzes dated on or before the current date in Japan Standard Time are eligible for random selection.

You can also use both widgets on the same webpage.

### JLPT Level Filtering

Use the optional `data-jlpt` attribute to restrict quizzes
according to the JLPT kanji level.

```html
<script src="https://yamagen.github.io/aqad-widget/aqad.js" data-mode="random" data-jlpt="3"></script>
```

| Attribute       | Kanji levels included |
| --------------- | --------------------- |
| `data-jlpt="5"` | N5                    |
| `data-jlpt="4"` | N5–N4                 |
| `data-jlpt="3"` | N5–N3                 |
| `data-jlpt="2"` | N5–N2                 |
| `data-jlpt="1"` | N5–N1                 |
| Omitted         | All quizzes           |

The filter applies only to the kanji in `word-ja`,
not to the entire conversation or explanatory notes.

Entries without kanji or containing unclassified kanji
are excluded when a JLPT level is specified.

Kanji levels are automatically determined using
`kanji-jlpt.json`. No manual level annotation is required
in `aqad.json`.

The kanji-level dictionary is loaded only when
JLPT filtering is requested.

These levels are approximate, not official JLPT classifications.

## Learning Modes

- **Browse** — Read a short conversation and its accompanying notes.
- **Type** — Type the target expression in romaji. Your input is automatically converted into kana, and character-level feedback is provided. You can revise your answer until it is correct.
- **Choice** — Select the appropriate expression from the available choices.

Audio recordings are available in all modes. Listening is optional.

### Kana Input in Type Mode

The built-in romaji-to-kana converter supports both hiragana and katakana.

No Japanese input method editor (IME) is required.

| Indicator | Input mode |
| --------- | ---------- |
| H (blue)  | Hiragana   |
| K (red)   | Katakana   |

- Turn off your system IME before typing.
- Press Space or click the H/K button to switch between hiragana and katakana.
- Switching modes does not change previously entered kana.
- Press Enter to check your answer.
- Revise individual characters and try again as needed.

For example, to enter `ネットでかえるよ`:

1. Switch to K mode and type `netto`.
2. Switch to H mode and type `dekaeruyo`.
3. Press Enter.

The input field and character-level feedback use aligned, fixed-width character positions to help learners identify and revise individual errors.

| Symbol | Feedback                                   |
| ------ | ------------------------------------------ |
| ○      | Correct character in the correct position  |
| △      | Matching character in a different position |
| ×      | Incorrect character                        |

The distinction between hiragana and katakana is included in the assessment.

Romanized Japanese and explanatory notes are revealed after a correct answer in Type mode.

## Pedagogical Principles

### Vocabulary, Not Kanji

The goal is not to memorize kanji, but to be able to read words and expressions written in kanji.

Kanji knowledge develops through encounters with words and expressions in meaningful contexts.

### Reading as a Means of Learning

Reading is not the final stage of vocabulary learning. Reading is a means of vocabulary learning.

Short conversations provide opportunities to encounter vocabulary, grammatical patterns, and expressions as they are actually used.

### Underspecification of Meaning

Complete understanding of a word is not a prerequisite for language use.

Learners may proceed with a partially specified understanding of a word and gradually refine it through subsequent encounters.

Knowing how a word is pronounced helps learners recognize it when they encounter it in spoken language.

### Phonological Categorization through Kana

The sounds encountered in spoken language exhibit considerable phonetic variation.

By typing in romaji and receiving feedback in kana, learners practice representing these variable sounds through the relatively stable categories of the Japanese sound system.

Romaji is an input method. Kana is the representation to be learned.

The ability to switch between hiragana and katakana also provides opportunities to learn how Japanese expressions are conventionally represented in writing.

### Incidental Learning by Design

The target of a quiz does not have to be the target of learning.

Learners may retain any part of the language they encounter, not necessarily the word being tested.

The pedagogical intention belongs to the designer; the immediate task belongs to the learner.

The aim is not to complete lexical knowledge before language use, but to enable further learning through language use.

### Orderless Learning

Language learning does not require a predetermined sequence of learning items.

In everyday life, learners encounter words and expressions through conversations, videos, reading, and other activities. These encounters do not necessarily follow a grammatical syllabus or a predefined order of difficulty.

Orderless Learning is an approach that supports learning through encounters and repeated encounters without imposing a fixed learning sequence.

The numbers assigned to learning items serve as identifiers, not as instructions for the order of learning. Learners can start anywhere, skip items, revisit familiar expressions, or explore unfamiliar ones. They do not need to remember where they left off.

Nor do learners need to complete a learning resource before engaging with authentic language. Watching a video, participating in a conversation, and using a learning resource are all part of the same learning process.

The role of a learning resource is to enrich these experiences rather than to prescribe a path that learners must follow.

**Design opportunities for encounters, not a prescribed order of learning.**

### The Right to Learn Privately

Learners should be able to study, make mistakes, repeat exercises,
and make progress without being observed, even by their teachers.

Just as learners can study quietly on their own in a library,
they should be able to learn privately in a digital environment.

Learning history belongs to the learner, not to the provider
of the learning materials.

Supporting learning does not require monitoring learners.

## Features

- Today's quiz or a randomly selected quiz
- Date-aware quiz selection based on JST
- Optional JLPT-based kanji filtering
- Three learning modes: Browse, Type, and Choice
- Short Japanese conversations
- Ruby annotations for kanji outside the quiz spot
- Romanized Japanese
- English translations
- Automatic romaji-to-kana conversion
- Hiragana and katakana input switching
- Keyboard and clickable H/K controls
- Character-level feedback with ○, △, and ×
- Aligned input and feedback positions
- Unlimited attempts
- Randomized answer choices
- MP3 audio recordings of conversations
- Short explanatory readings
- Responsive layout
- CSS isolation using Shadow DOM
- Automatic data updates

## Demo

https://yamagen.github.io/aqad-widget/

## Requirements

- A web browser with JavaScript enabled
- A website that allows external JavaScript

No API key, account registration, database, external JavaScript library, or server-side program is required.

## Data Source

### A Quiz A Day / Japanese (AQAD/J)

- Repository: https://github.com/yamagen/aqad-widget
- JSON: https://yamagen.github.io/aqad-widget/aqad.json

All learning modes are generated from a single JSON dataset.

The dataset is independent of the presentation and quiz-generation mechanisms. New learning modes can therefore be developed without rewriting existing learning materials.

No manual data updates are required on the host website.

### Kanji JLPT Level Data

- `kanji-jlpt.json` uses the non-null `jlpt_new` values from David Gouveia's [Kanji Data](https://github.com/davidluzgouveia/kanji-data/blob/00fd7079c3890f430759536f91aa5e854ec0ca4f/kanji.json), which credits Jonathan Waller's JLPT Resources for the level estimates.

### Audio

Local audio synthesis for AQAD/J is being developed using
[VOICEVOX CORE](https://github.com/VOICEVOX/voicevox_core)
and [AivisSpeech](https://aivis-project.com/).

### Acknowledgments

We gratefully acknowledge the developers of VOICEVOX CORE
and AivisSpeech, as well as the creators of their voice models,
for making speech synthesis technology accessible to the public.

## Book Generation

AQAD/J is also available in book form. The HTML and PDF books
are generated directly from `aqad.json`.

### Requirements

- Bash and GNU coreutils
- jq
- Node.js and npm
- Vivliostyle CLI (installed or available in the local npm cache)

### Build

```bash
./build-aqad-last.sh
```

The script generates the latest volume in the `build/` directory.
Each volume contains up to 100 entries in ascending numerical order,
formatted in B5 size with an illustrated cover and a colophon.

For example, the first complete volume is generated as:

- `build/AQAD-001-100.html`
- `build/AQAD-001-100.pdf`

The books are designed for reading Japanese through short conversations,
rather than memorizing individual kanji.

### Kanji Index

The books include a kanji index organized by stroke count.

The index covers kanji appearing in the conversations, including those outside the quiz targets.

Entry numbers printed in bold indicate occurrences in the target expressions. Other entry numbers indicate occurrences elsewhere in the conversations.

An introductory guide explains how to count kanji strokes.

A stroke is a unit of writing movement, not a geometric line segment.

Stroke counting is a means of finding kanji, not a learning objective in itself.

The index provides another way to revisit words and expressions in meaningful contexts.

### Preservation and Distribution

The books contain no audio links or playback controls and are independent
of online audio services. Audio resources are maintained separately.

The HTML and PDF books are intended for long-term preservation and
distribution through Zenodo.

## The AQAD/J Mascot

<img src="images/aqadSticker01.png" alt="AQAD/J Reptile" width="150" align="right">

The AQAD/J mascot, **Repo-chan**, is a blue reptile wearing headphones, reading, writing, and learning with a computer.

Repa-chan and Repo-chan were named on December 24, 2026.

The idea of the reptile originated from **SpRep**, an abbreviation of Spaced Repetition.

The mascot represents the enjoyment of encountering, practicing, and rediscovering Japanese through everyday learning.

AQAD/J shares its reptile motif with its sister project, AEAD/J, whose pink reptile, **Repa-chan**, speaks into a microphone.

Together, they represent complementary aspects of language learning: encountering language and using language.

## Future Development: SpRep

SpRep is a planned open, privacy-preserving spaced repetition mechanism for language learning.

Its central question is:

**Which item should the learner encounter next?**

The proposed design includes:

- Learner-owned learning history
- Browser-local storage
- Timestamped learning events
- History-based selection of learning items
- JSON export and import
- No centralized collection of individual learning histories

The learning mechanism is intended to remain independent of the learning materials and reusable across different educational widgets.

**Open algorithms, private learning.**

SpRep is currently in the design stage and has not yet been implemented.

## Related Project

<img src="images/aeadSticker02.png" alt="AEAD/J mascot" width="150" align="right">

An Expression A Day / Japanese (AEAD/J).

- Repository: https://github.com/yamagen/aeadj
- Widget: https://yamagen.github.io/aead-widget/
- Widget repository: https://github.com/yamagen/aead-widget
- Search: https://aead-search.onrender.com/

## Author

Hilofumi Yamamoto, Ph.D. (Institute of Science Tokyo)

## License

### Software

The original source code and build scripts are licensed under the
MIT License. See [LICENSE](LICENSE).

### Educational Materials

The original AQAD/J dataset, audio recordings, illustrations, and
generated HTML and PDF books are licensed under the
[Creative Commons Attribution-ShareAlike 4.0 International License
(CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/).

Third-party code, data, and materials remain subject to their respective
licenses and applicable terms.

// Words shown in the daily vocabulary card and the word game.
class VocabWord {
  const VocabWord(this.word, this.type, this.meaning, this.example, this.urdu);
  final String word;
  final String type;
  final String meaning;
  final String example;

  /// Urdu meaning.
  final String urdu;
}

const List<VocabWord> kVocabWords = [
  VocabWord('Ephemeral', 'adjective', 'Lasting for a very short time.', 'Fame can be ephemeral; hard work lasts.', 'عارضی، قلیل المدت'),
  VocabWord('Diligent', 'adjective', 'Showing careful and persistent effort.', 'A diligent student revises a little every day.', 'محنتی، جفاکش'),
  VocabWord('Ambiguous', 'adjective', 'Open to more than one meaning.', 'The question was ambiguous, so she asked for clarity.', 'مبہم، دو معنی والا'),
  VocabWord('Resilient', 'adjective', 'Able to recover quickly from difficulty.', 'Resilient learners treat mistakes as practice.', 'لچکدار، جلد سنبھل جانے والا'),
  VocabWord('Meticulous', 'adjective', 'Very careful and precise about details.', 'He kept meticulous notes for every chapter.', 'نہایت محتاط اور باریک بین'),
  VocabWord('Candid', 'adjective', 'Honest and straightforward.', 'Thank you for your candid feedback.', 'صاف گو، کھرا'),
  VocabWord('Benevolent', 'adjective', 'Kind and generous.', 'The benevolent teacher stayed late to help.', 'مہربان، فیاض'),
  VocabWord('Pragmatic', 'adjective', 'Dealing with things sensibly and realistically.', 'Take a pragmatic approach: solve easy questions first.', 'عملی، حقیقت پسند'),
  VocabWord('Eloquent', 'adjective', 'Fluent and persuasive in speaking or writing.', 'Her eloquent speech won the debate.', 'فصیح، خوش بیان'),
  VocabWord('Tenacious', 'adjective', 'Holding firmly to a goal; persistent.', 'Be tenacious: keep going even when it is hard.', 'ثابت قدم، اٹل'),
  VocabWord('Inevitable', 'adjective', 'Certain to happen; unavoidable.', 'With steady practice, improvement is inevitable.', 'ناگزیر، لازمی'),
  VocabWord('Lucid', 'adjective', 'Clear and easy to understand.', 'The teacher gave a lucid explanation.', 'واضح، صاف سمجھ آنے والا'),
  VocabWord('Scrutinize', 'verb', 'To examine something very carefully.', 'Scrutinize each option before you answer.', 'باریکی سے جانچنا'),
  VocabWord('Alleviate', 'verb', 'To make a problem or pain less severe.', 'A short walk can alleviate exam stress.', 'کم کرنا، تکلیف ہلکی کرنا'),
  VocabWord('Procrastinate', 'verb', 'To delay doing something that must be done.', 'Do not procrastinate; start with five minutes.', 'ٹال مٹول کرنا'),
  VocabWord('Elaborate', 'verb', 'To explain in more detail.', 'Could you elaborate on your answer?', 'تفصیل سے بیان کرنا'),
  VocabWord('Mitigate', 'verb', 'To reduce the seriousness of something.', 'Revision helps mitigate exam anxiety.', 'شدت کم کرنا'),
  VocabWord('Advocate', 'verb', 'To publicly support an idea or cause.', 'She advocates reading every day.', 'حمایت کرنا، وکالت کرنا'),
  VocabWord('Comprehend', 'verb', 'To understand fully.', 'Read slowly so you comprehend each paragraph.', 'پوری طرح سمجھنا'),
  VocabWord('Endeavor', 'noun', 'A serious attempt to achieve something.', 'Learning a language is a worthwhile endeavor.', 'کوشش، سعی'),
  VocabWord('Pinnacle', 'noun', 'The highest point of achievement.', 'Winning the final was the pinnacle of her career.', 'عروج، بلند ترین مقام'),
  VocabWord('Paradox', 'noun', 'A statement that seems contradictory but may be true.', 'It is a paradox that the more you learn, the more you realise you don\'t know.', 'تضاد، متضاد بات'),
  VocabWord('Aspiration', 'noun', 'A strong hope or ambition.', 'His aspiration is to become a doctor.', 'آرزو، بلند عزم'),
  VocabWord('Integrity', 'noun', 'Being honest and having strong moral principles.', 'Integrity matters most when no one is watching.', 'دیانت داری، کردار کی مضبوطی'),
  VocabWord('Perseverance', 'noun', 'Continued effort despite difficulty.', 'Perseverance turns small steps into big results.', 'استقامت، مسلسل کوشش'),
  VocabWord('Catalyst', 'noun', 'Something that causes change or action.', 'One good teacher can be a catalyst for success.', 'محرک، تبدیلی کا سبب'),
  VocabWord('Hypothesis', 'noun', 'A proposed explanation to be tested.', 'The experiment tested her hypothesis.', 'مفروضہ، قیاس'),
  VocabWord('Fluctuate', 'verb', 'To rise and fall irregularly.', 'Prices fluctuate from week to week.', 'اتار چڑھاؤ آنا'),
  VocabWord('Substantial', 'adjective', 'Large in amount or importance.', 'She made substantial progress this month.', 'خاطر خواہ، کافی بڑا'),
  VocabWord('Concise', 'adjective', 'Giving much information in few words.', 'Write a concise summary of the chapter.', 'مختصر اور جامع'),
  VocabWord('Vivid', 'adjective', 'Producing strong, clear images in the mind.', 'He gave a vivid description of the storm.', 'روشن، واضح اور جاندار'),
  VocabWord('Obsolete', 'adjective', 'No longer used; out of date.', 'Typewriters are obsolete in most offices.', 'متروک، فرسودہ'),
  VocabWord('Versatile', 'adjective', 'Able to adapt to many functions.', 'A versatile learner uses videos, notes and quizzes.', 'ہمہ جہت، کئی کام کرنے والا'),
  VocabWord('Prudent', 'adjective', 'Acting with care and thought for the future.', 'It is prudent to start revising early.', 'دانش مند، محتاط'),
  VocabWord('Zealous', 'adjective', 'Showing great energy for a cause.', 'The zealous volunteers cleaned the whole park.', 'پرجوش، پرعزم'),
  VocabWord('Intrepid', 'adjective', 'Fearless and adventurous.', 'The intrepid explorer crossed the desert.', 'بے خوف، نڈر'),
  VocabWord('Contemplate', 'verb', 'To think deeply about something.', 'Contemplate your goals before you plan.', 'غور و فکر کرنا'),
  VocabWord('Cultivate', 'verb', 'To develop a quality or skill.', 'Cultivate the habit of reading daily.', 'پروان چڑھانا، نکھارنا'),
  VocabWord('Illuminate', 'verb', 'To light up or make clearer.', 'The example helped illuminate the idea.', 'روشن کرنا، واضح کرنا'),
  VocabWord('Rectify', 'verb', 'To put something right.', 'Rectify mistakes by reviewing the explanation.', 'درست کرنا، اصلاح کرنا'),
  VocabWord('Persuade', 'verb', 'To convince someone through reasoning.', 'He persuaded his friends to join the study group.', 'قائل کرنا'),
  VocabWord('Gratitude', 'noun', 'The quality of being thankful.', 'She wrote a note of gratitude to her teacher.', 'شکر گزاری'),
  VocabWord('Curiosity', 'noun', 'A strong desire to learn or know.', 'Curiosity is the engine of learning.', 'تجسس، جاننے کا شوق'),
  VocabWord('Ingenuity', 'noun', 'Cleverness and originality in solving problems.', 'The students showed ingenuity in building the model.', 'ذہانت، تخلیقی سوجھ بوجھ'),
  VocabWord('Consensus', 'noun', 'General agreement among a group.', 'The class reached a consensus on the topic.', 'اتفاقِ رائے'),
  VocabWord('Dilemma', 'noun', 'A difficult choice between two options.', 'He faced a dilemma: study or rest.', 'مخمصہ، دو راہا'),
  VocabWord('Hindrance', 'noun', 'Something that makes progress difficult.', 'Distraction is a big hindrance to focus.', 'رکاوٹ'),
  VocabWord('Empathy', 'noun', 'The ability to understand others\' feelings.', 'Good leaders show empathy.', 'ہمدردی، دوسروں کا درد سمجھنا'),
  VocabWord('Vigilant', 'adjective', 'Keeping careful watch for possible danger.', 'Stay vigilant about careless mistakes.', 'چوکس، ہوشیار'),
  VocabWord('Notorious', 'adjective', 'Famous for something bad.', 'The road is notorious for traffic jams.', 'بدنام'),
  VocabWord('Authentic', 'adjective', 'Genuine; real.', 'He gave an authentic account of events.', 'اصلی، مستند'),
  VocabWord('Abundant', 'adjective', 'Existing in large quantities.', 'Resources for learning are abundant online.', 'بہت زیادہ، وافر'),
  VocabWord('Reluctant', 'adjective', 'Unwilling and hesitant.', 'She was reluctant to speak in class.', 'ہچکچانے والا، غیر آمادہ'),
  VocabWord('Spontaneous', 'adjective', 'Done naturally without planning.', 'The crowd gave a spontaneous cheer.', 'بے ساختہ، خود بخود'),
  VocabWord('Compelling', 'adjective', 'Evoking strong interest or belief.', 'She made a compelling argument.', 'پرزور، قائل کرنے والا'),
  VocabWord('Adept', 'adjective', 'Very skilled at something.', 'He is adept at solving puzzles.', 'ماہر، مشاق'),
  VocabWord('Frugal', 'adjective', 'Careful about spending money or resources.', 'A frugal student buys used books.', 'کفایت شعار'),
  VocabWord('Humble', 'adjective', 'Not proud; modest.', 'Despite her success, she stayed humble.', 'عاجز، منکسر المزاج'),
  VocabWord('Innovate', 'verb', 'To introduce new ideas or methods.', 'Great students innovate their own study methods.', 'نئی چیز ایجاد کرنا'),
  VocabWord('Navigate', 'verb', 'To find the way through something complex.', 'Learn to navigate the syllabus step by step.', 'راستہ تلاش کرنا، سمت طے کرنا'),
  VocabWord('Retain', 'verb', 'To keep or continue to have.', 'Spaced revision helps you retain facts.', 'یاد رکھنا، برقرار رکھنا'),
  VocabWord('Sustain', 'verb', 'To keep something going over time.', 'Short breaks help you sustain focus.', 'قائم رکھنا، سہارا دینا'),
];

/// The same word for everyone on a given calendar day.
VocabWord wordOfTheDay([DateTime? now]) {
  final d = now ?? DateTime.now();
  final dayNumber =
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
  return kVocabWords[dayNumber % kVocabWords.length];
}

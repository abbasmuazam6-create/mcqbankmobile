// Words shown in the daily vocabulary card and the word game.
class VocabWord {
  const VocabWord(this.word, this.type, this.meaning, this.example);
  final String word;
  final String type;
  final String meaning;
  final String example;
}

const List<VocabWord> kVocabWords = [
  VocabWord('Ephemeral', 'adjective', 'Lasting for a very short time.', 'Fame can be ephemeral; hard work lasts.'),
  VocabWord('Diligent', 'adjective', 'Showing careful and persistent effort.', 'A diligent student revises a little every day.'),
  VocabWord('Ambiguous', 'adjective', 'Open to more than one meaning.', 'The question was ambiguous, so she asked for clarity.'),
  VocabWord('Resilient', 'adjective', 'Able to recover quickly from difficulty.', 'Resilient learners treat mistakes as practice.'),
  VocabWord('Meticulous', 'adjective', 'Very careful and precise about details.', 'He kept meticulous notes for every chapter.'),
  VocabWord('Candid', 'adjective', 'Honest and straightforward.', 'Thank you for your candid feedback.'),
  VocabWord('Benevolent', 'adjective', 'Kind and generous.', 'The benevolent teacher stayed late to help.'),
  VocabWord('Pragmatic', 'adjective', 'Dealing with things sensibly and realistically.', 'Take a pragmatic approach: solve easy questions first.'),
  VocabWord('Eloquent', 'adjective', 'Fluent and persuasive in speaking or writing.', 'Her eloquent speech won the debate.'),
  VocabWord('Tenacious', 'adjective', 'Holding firmly to a goal; persistent.', 'Be tenacious: keep going even when it is hard.'),
  VocabWord('Inevitable', 'adjective', 'Certain to happen; unavoidable.', 'With steady practice, improvement is inevitable.'),
  VocabWord('Lucid', 'adjective', 'Clear and easy to understand.', 'The teacher gave a lucid explanation.'),
  VocabWord('Scrutinize', 'verb', 'To examine something very carefully.', 'Scrutinize each option before you answer.'),
  VocabWord('Alleviate', 'verb', 'To make a problem or pain less severe.', 'A short walk can alleviate exam stress.'),
  VocabWord('Procrastinate', 'verb', 'To delay doing something that must be done.', 'Do not procrastinate; start with five minutes.'),
  VocabWord('Elaborate', 'verb', 'To explain in more detail.', 'Could you elaborate on your answer?'),
  VocabWord('Mitigate', 'verb', 'To reduce the seriousness of something.', 'Revision helps mitigate exam anxiety.'),
  VocabWord('Advocate', 'verb', 'To publicly support an idea or cause.', 'She advocates reading every day.'),
  VocabWord('Comprehend', 'verb', 'To understand fully.', 'Read slowly so you comprehend each paragraph.'),
  VocabWord('Endeavor', 'noun', 'A serious attempt to achieve something.', 'Learning a language is a worthwhile endeavor.'),
  VocabWord('Pinnacle', 'noun', 'The highest point of achievement.', 'Winning the final was the pinnacle of her career.'),
  VocabWord('Paradox', 'noun', 'A statement that seems contradictory but may be true.', 'It is a paradox that the more you learn, the more you realise you don\'t know.'),
  VocabWord('Aspiration', 'noun', 'A strong hope or ambition.', 'His aspiration is to become a doctor.'),
  VocabWord('Integrity', 'noun', 'Being honest and having strong moral principles.', 'Integrity matters most when no one is watching.'),
  VocabWord('Perseverance', 'noun', 'Continued effort despite difficulty.', 'Perseverance turns small steps into big results.'),
  VocabWord('Catalyst', 'noun', 'Something that causes change or action.', 'One good teacher can be a catalyst for success.'),
  VocabWord('Hypothesis', 'noun', 'A proposed explanation to be tested.', 'The experiment tested her hypothesis.'),
  VocabWord('Fluctuate', 'verb', 'To rise and fall irregularly.', 'Prices fluctuate from week to week.'),
  VocabWord('Substantial', 'adjective', 'Large in amount or importance.', 'She made substantial progress this month.'),
  VocabWord('Concise', 'adjective', 'Giving much information in few words.', 'Write a concise summary of the chapter.'),
  VocabWord('Vivid', 'adjective', 'Producing strong, clear images in the mind.', 'He gave a vivid description of the storm.'),
  VocabWord('Obsolete', 'adjective', 'No longer used; out of date.', 'Typewriters are obsolete in most offices.'),
  VocabWord('Versatile', 'adjective', 'Able to adapt to many functions.', 'A versatile learner uses videos, notes and quizzes.'),
  VocabWord('Prudent', 'adjective', 'Acting with care and thought for the future.', 'It is prudent to start revising early.'),
  VocabWord('Zealous', 'adjective', 'Showing great energy for a cause.', 'The zealous volunteers cleaned the whole park.'),
  VocabWord('Intrepid', 'adjective', 'Fearless and adventurous.', 'The intrepid explorer crossed the desert.'),
  VocabWord('Contemplate', 'verb', 'To think deeply about something.', 'Contemplate your goals before you plan.'),
  VocabWord('Cultivate', 'verb', 'To develop a quality or skill.', 'Cultivate the habit of reading daily.'),
  VocabWord('Illuminate', 'verb', 'To light up or make clearer.', 'The example helped illuminate the idea.'),
  VocabWord('Rectify', 'verb', 'To put something right.', 'Rectify mistakes by reviewing the explanation.'),
  VocabWord('Persuade', 'verb', 'To convince someone through reasoning.', 'He persuaded his friends to join the study group.'),
  VocabWord('Gratitude', 'noun', 'The quality of being thankful.', 'She wrote a note of gratitude to her teacher.'),
  VocabWord('Curiosity', 'noun', 'A strong desire to learn or know.', 'Curiosity is the engine of learning.'),
  VocabWord('Ingenuity', 'noun', 'Cleverness and originality in solving problems.', 'The students showed ingenuity in building the model.'),
  VocabWord('Consensus', 'noun', 'General agreement among a group.', 'The class reached a consensus on the topic.'),
  VocabWord('Dilemma', 'noun', 'A difficult choice between two options.', 'He faced a dilemma: study or rest.'),
  VocabWord('Hindrance', 'noun', 'Something that makes progress difficult.', 'Distraction is a big hindrance to focus.'),
  VocabWord('Empathy', 'noun', 'The ability to understand others\' feelings.', 'Good leaders show empathy.'),
  VocabWord('Vigilant', 'adjective', 'Keeping careful watch for possible danger.', 'Stay vigilant about careless mistakes.'),
  VocabWord('Notorious', 'adjective', 'Famous for something bad.', 'The road is notorious for traffic jams.'),
  VocabWord('Authentic', 'adjective', 'Genuine; real.', 'He gave an authentic account of events.'),
  VocabWord('Abundant', 'adjective', 'Existing in large quantities.', 'Resources for learning are abundant online.'),
  VocabWord('Reluctant', 'adjective', 'Unwilling and hesitant.', 'She was reluctant to speak in class.'),
  VocabWord('Spontaneous', 'adjective', 'Done naturally without planning.', 'The crowd gave a spontaneous cheer.'),
  VocabWord('Compelling', 'adjective', 'Evoking strong interest or belief.', 'She made a compelling argument.'),
  VocabWord('Adept', 'adjective', 'Very skilled at something.', 'He is adept at solving puzzles.'),
  VocabWord('Frugal', 'adjective', 'Careful about spending money or resources.', 'A frugal student buys used books.'),
  VocabWord('Humble', 'adjective', 'Not proud; modest.', 'Despite her success, she stayed humble.'),
  VocabWord('Innovate', 'verb', 'To introduce new ideas or methods.', 'Great students innovate their own study methods.'),
  VocabWord('Navigate', 'verb', 'To find the way through something complex.', 'Learn to navigate the syllabus step by step.'),
  VocabWord('Retain', 'verb', 'To keep or continue to have.', 'Spaced revision helps you retain facts.'),
  VocabWord('Sustain', 'verb', 'To keep something going over time.', 'Short breaks help you sustain focus.'),
];

/// The same word for everyone on a given calendar day.
VocabWord wordOfTheDay([DateTime? now]) {
  final d = now ?? DateTime.now();
  final dayNumber =
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
  return kVocabWords[dayNumber % kVocabWords.length];
}

#include "SpokenReference.h"
#include "BookMatcher.h"
#include <QMap>
#include <QRegularExpression>
#include <QSet>

namespace {
const QMap<QString, int> &numbers() {
    static const auto values = [] {
        QMap<QString, int> result;
        const QStringList english { "zero", "one", "two", "three", "four", "five", "six", "seven",
            "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen",
            "sixteen", "seventeen", "eighteen", "nineteen" };
        const QStringList ordinals { "zeroth", "first", "second", "third", "fourth", "fifth",
            "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth", "thirteenth",
            "fourteenth", "fifteenth", "sixteenth", "seventeenth", "eighteenth", "nineteenth" };
        const QStringList telugu { "సున్నా", "ఒకటి", "రెండు", "మూడు", "నాలుగు", "ఐదు", "ఆరు", "ఏడు",
            "ఎనిమిది", "తొమ్మిది", "పది", "పదకొండు", "పన్నెండు", "పదమూడు", "పద్నాలుగు", "పదిహేను", "పదహారు",
            "పదిహేడు", "పద్దెనిమిది", "పంతొమ్మిది" };
        const QStringList teluguOrdinals { "", "మొదటి", "రెండవ", "మూడవ", "నాలుగవ", "ఐదవ", "ఆరవ", "ఏడవ",
            "ఎనిమిదవ", "తొమ్మిదవ", "పదవ", "పదకొండవ", "పన్నెండవ", "పదమూడవ", "పద్నాలుగవ", "పదిహేనవ", "పదహారవ",
            "పదిహేడవ", "పద్దెనిమిదవ", "పంతొమ్మిదవ" };
        for (int i = 0; i < english.size(); ++i) {
            result[english[i]] = result[ordinals[i]] = result[telugu[i]] = i;
            if (!teluguOrdinals[i].isEmpty()) {
                result[teluguOrdinals[i]] = i;
                if (teluguOrdinals[i].endsWith("వ")) {
                    result[teluguOrdinals[i].chopped(1) + "ో"] = i;
                }
            }
        }
        const QStringList romanized { "sunna", "okati", "rendu", "mudu", "nalugu", "aidu", "aru",
            "edu", "enimidi", "tommidi", "padi", "padakondu", "pannendu", "padamudu", "padnalugu",
            "padihenu", "padaharu", "padihedu", "paddenimidi", "pantommidi" };
        for (int i = 0; i < romanized.size(); ++i) {
            result[romanized[i]] = i;
        }
        result["modati"] = 1;
        result["modu"] = 3;
        result["rendava"] = 2;
        result["mudava"] = 3;
        result["padaharava"] = 16;
        const QStringList tens { "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty",
            "ninety" };
        const QStringList tensOrdinal { "twentieth", "thirtieth", "fortieth", "fiftieth",
            "sixtieth", "seventieth", "eightieth", "ninetieth" };
        const QStringList teluguTens { "ఇరవై", "ముప్పై", "నలభై", "యాభై", "అరవై", "డెబ్బై", "ఎనభై", "తొంభై" };
        for (int i = 0; i < tens.size(); ++i) {
            const int value = (i + 2) * 10;
            result[tens[i]] = result[tensOrdinal[i]] = result[teluguTens[i]] = value;
            result[teluguTens[i] + "వ"] = value;
            for (int j = 1; j <= 9; ++j) {
                result[teluguTens[i] + telugu[j]] = value + j;
                result[teluguTens[i] + teluguOrdinals[j]] = value + j;
            }
        }
        result["పదునాలుగు"] = result["పద్నాలుగు"] = 14;
        result["పద్దెనిమిది"] = result["పదునెనిమిది"] = 18;
        result["ఒకటవ"] = result["ఒకటో"] = 1;
        result["రెండో"] = 2;
        result["మూడో"] = 3;
        return result;
    }();
    return values;
}

bool chapterLabel(const QString &s) {
    return s == "chapter" || s == "chapters" || s == "అధ్యాయం" || s == "అధ్యాయము" || s == "అధ్యాయంలో"
        || s == "అధ్యాయములో" || s == "అధ్యాయంలోని" || s == "adhyayam" || s == "adhyayamu";
}

bool verseLabel(const QString &s) {
    return s == "verse" || s == "verses" || s == "వచనం" || s == "వచనము" || s == "వాక్యం"
        || s == "వచనంలో" || s == "వచనములో" || s == "వచనాలు" || s == "వచనములు" || s == "vachanam"
        || s == "vachanamu";
}

QString numberSound(QString word) {
    word = BookMatcher::romanize(word);
    // Indic scripts differ in how they spell voiced stops (d/t, g/k, b/p).
    word.replace('d', 't');
    word.replace('g', 'k');
    word.replace('b', 'p');
    return word;
}

QString numberAlias(const QString &word) {
    static const auto aliases = [] {
        QMap<QString, QMap<int, QString>> result;
        for (auto it = numbers().cbegin(); it != numbers().cend(); ++it) {
            result[numberSound(it.key())][it.value()] = it.key();
        }
        return result;
    }();
    const auto candidates = aliases.value(numberSound(word));
    return candidates.size() == 1 ? candidates.first() : QString();
}
}

QString SpokenReference::normalize(const QString &speech) {
    auto text = BookMatcher::normalize(speech.left(2000));
    text.replace(QRegularExpression("([0-9]+)(st|nd|rd|th)\\b"), "\\1");
    // Hyphens within spoken numbers are not verse ranges.
    text.replace(QRegularExpression("([a-z])[-]([a-z])"), "\\1 \\2");
    auto words = text.split(QRegularExpression("\\s+"), Qt::SkipEmptyParts);
    for (auto &word : words) {
        word.remove(QRegularExpression("^[,;.!?]+|[,;.!?]+$"));
        if (!numbers().contains(word)) {
            const auto alias = numberAlias(word);
            if (!alias.isEmpty()) {
                word = alias;
            } else if (QRegularExpression("^[a-z]+$").match(word).hasMatch()) {
                word.replace(QRegularExpression("([aeiou])\\1+"), "\\1");
            }
        }
    }
    QStringList result;
    for (int i = 0; i < words.size(); ++i) {
        auto word = words[i];
        if (word == "నూట" || word == "నూరు") {
            int value = 100;
            if (i + 1 < words.size() && numbers().contains(words[i + 1])) {
                value += numbers()[words[++i]];
                if (value % 10 == 0 && i + 1 < words.size() && numbers().value(words[i + 1], -1) > 0
                    && numbers().value(words[i + 1]) < 10) {
                    value += numbers()[words[++i]];
                }
            }
            result += QString::number(value);
        } else if (numbers().contains(word)) {
            int value = numbers()[word];
            if (i + 1 < words.size()
                && (words[i + 1] == "hundred" || words[i + 1] == "hundredth")) {
                value *= 100;
                ++i;
                if (i + 1 < words.size() && words[i + 1] == "and") {
                    ++i;
                }
                if (i + 1 < words.size() && numbers().contains(words[i + 1])) {
                    value += numbers()[words[++i]];
                }
            }
            if (value >= 20 && value % 10 == 0 && i + 1 < words.size()
                && numbers().value(words[i + 1], -1) > 0 && numbers().value(words[i + 1]) < 10) {
                value += numbers()[words[++i]];
            }
            result += QString::number(value);
        } else {
            result += word;
        }
    }
    return result.join(' ');
}

QVariantList SpokenReference::extract(const QString &speech, const QVariantList &books) {
    auto text = normalize(speech);
    // "chapter three John" is not the numbered book "3 John". Keep labelled
    // numbers outside book aliases while retaining them for role extraction.
    auto referenceWords = text.split(' ', Qt::SkipEmptyParts);
    for (int i = 0; i + 1 < referenceWords.size(); ++i) {
        if ((chapterLabel(referenceWords[i]) || verseLabel(referenceWords[i]))
            && QRegularExpression("^[0-9]+$").match(referenceWords[i + 1]).hasMatch()) {
            referenceWords.insert(i + 2, "|");
            i += 2;
        }
    }
    text = referenceWords.join(' ');
    text.replace(QRegularExpression("([0-9]+\\s+[0-9]+)\\s+"), "\\1 | ");
    const auto mentions = BookMatcher::mentions(text, books);
    if (mentions.isEmpty()) {
        return {};
    }
    QVariantList result;
    QSet<QString> seen;
    for (int b = 0; b < mentions.size(); ++b) {
        const auto book = mentions[b].toMap();
        const int start = book["start"].toInt(), end = start + book["length"].toInt();
        // Multiple references in one utterance are separated at book boundaries.
        const int left = b == 0 ? 0 : start;
        const int right
            = b + 1 < mentions.size() ? mentions[b + 1].toMap()["start"].toInt() : text.size();
        QString clause = text.mid(left, right - left);
        clause.replace(start - left, end - start, QString(end - start, ' '));
        QStringList tokens;
        auto scan = QRegularExpression("[\\p{L}\\p{M}]+|[0-9]+|[:–-]").globalMatch(clause);
        while (scan.hasNext()) {
            tokens += scan.next().captured();
        }
        QList<int> positions;
        for (int i = 0; i < tokens.size(); ++i) {
            if (QRegularExpression("^[0-9]+$").match(tokens[i]).hasMatch()) {
                positions += i;
            }
        }
        int chapter = 0, verse = 0;
        QSet<int> used;
        bool conflict = false;
        for (int i = 0; i < tokens.size(); ++i) {
            const bool c = chapterLabel(tokens[i]), v = verseLabel(tokens[i]);
            if (!c && !v) {
                continue;
            }
            int p = -1;
            const bool after = positions.contains(i + 1) && !used.contains(i + 1);
            const bool nextLabel = i + 2 < tokens.size()
                && (chapterLabel(tokens[i + 2]) || verseLabel(tokens[i + 2]));
            const bool numberBeforeBook
                = QRegularExpression("[0-9]").match(text.mid(left, start - left)).hasMatch();
            if (v && after && !nextLabel && !numberBeforeBook) {
                p = i + 1; // "John 3 verse 16" uses an unlabelled chapter.
            } else if (positions.contains(i - 1) && !used.contains(i - 1)) {
                p = i - 1;
            } else if (positions.contains(i + 1) && !used.contains(i + 1)) {
                p = i + 1;
            }
            if (p < 0) {
                continue;
            }
            int &target = c ? chapter : verse;
            if (target && target != tokens[p].toInt()) {
                conflict = true;
            }
            target = tokens[p].toInt();
            used.insert(p);
        }
        if (conflict || positions.size() != 2) {
            continue;
        }
        auto add = [&](int c, int v, bool ambiguous) {
            if (c < 1 || c > 150 || v < 1 || v > 176) {
                return;
            }
            const auto codes = book["codes"].toStringList();
            for (const auto &code : codes) {
                const auto query = code + QString(" %1:%2").arg(c).arg(v);
                if (!seen.contains(query)) {
                    seen.insert(query);
                    result += QVariantMap { { "query", query },
                        { "ambiguous", ambiguous || codes.size() > 1 || book["phonetic"].toBool() },
                        { "heard", speech.left(500) } };
                }
            }
        };
        if (chapter || verse) {
            for (const int p : positions) {
                if (!used.contains(p)) {
                    if (!chapter) {
                        chapter = tokens[p].toInt();
                    } else if (!verse) {
                        verse = tokens[p].toInt();
                    }
                }
            }
            add(chapter, verse, false);
        } else {
            const int p = positions[0], q = positions[1];
            const bool colon = q == p + 2 && tokens[p + 1] == ":";
            const bool adjacent = q == p + 1;
            // Do not interpret arbitrary sermon prose containing a book and two numbers.
            if (!colon && !adjacent) {
                continue;
            }
            const bool bookFirst = text.mid(left, start - left).trimmed().isEmpty()
                || !QRegularExpression("[0-9]").match(text.mid(left, start - left)).hasMatch();
            const bool ambiguous = !colon && !bookFirst;
            add(tokens[p].toInt(), tokens[q].toInt(), ambiguous);
            if (ambiguous) {
                add(tokens[q].toInt(), tokens[p].toInt(), true);
            }
        }
    }
    return result;
}

QString SpokenReference::appendFragment(const QString &previous, const QString &fragment) {
    auto a = previous.simplified().split(' ', Qt::SkipEmptyParts);
    const auto b = fragment.simplified().split(' ', Qt::SkipEmptyParts);
    for (int n = qMin(qMin(a.size(), b.size()), qsizetype(30)); n > 0; --n) {
        if (a.mid(a.size() - n).join(' ').compare(b.mid(0, n).join(' '), Qt::CaseInsensitive)
            == 0) {
            a += b.mid(n);
            return a.join(' ').right(1000);
        }
    }
    a += b;
    return a.join(' ').right(1000);
}

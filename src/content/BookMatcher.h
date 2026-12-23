#pragma once
#include <QStringList>
#include <QVariantList>

// Translation-independent reference resolution. No verse text is generated or modified.
namespace BookMatcher {
struct Result {
    bool handled = false;
    QString query, code, error;
    QVariantList choices;
};

QString normalize(const QString &text);
QString romanize(const QString &text);
// Exact multilingual book mentions, longest overlapping alias first. Offsets refer to
// normalize(text).
QVariantList mentions(const QString &text, const QVariantList &knownBooks);
Result resolve(
    const QString &text, const QVariantList &knownBooks, const QVariantList &availableBooks);
}

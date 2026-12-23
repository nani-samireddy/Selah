#pragma once
#include <QString>
#include <QVariantList>

// Extracts references, never scripture text. Unlabelled reversed numbers remain choices.
namespace SpokenReference {
QString normalize(const QString &speech);
QVariantList extract(const QString &speech, const QVariantList &books);
QString appendFragment(const QString &previous, const QString &fragment);
}

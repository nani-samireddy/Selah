#include "MediaLibrary.h"
#include "PresentationLibrary.h"
#include "TemplateDefinition.h"
#include "TemplatePresets.h"
#include "TemplateStore.h"
#include <cmath>
#include <QCryptographicHash>
#include <QDebug>
#include <QFile>
#include <QFontDatabase>
#include <QImageReader>
#include <QSet>
#include <QTemporaryDir>
#include <QUrl>

int TemplatePresets::selfTest() {
    for (const auto &family :
        { "Public Sans", "Cormorant Garamond", "Antic Didone", "Bebas Neue", "Allura",
            "Patrick Hand", "Barlow Condensed", "Lato", "Freckle Face", "Noto Sans Telugu" }) {
        if (!QFontDatabase::families().contains(QString::fromLatin1(family))) {
            qCritical() << "Missing offline template font:" << family;
            return 10;
        }
    }
    QTemporaryDir directory;
    TemplateStore store(nullptr, directory.path());
    PresentationLibrary presentations(nullptr, directory.path());
    MediaLibrary media;
    QString error = install(store, &media, directory.path());
    if (!error.isEmpty() || store.layouts().size() != 41
        || !presentations.presentations().isEmpty()) {
        qCritical() << "Template preset installation failed:" << error;
        return 1;
    }
    QString mediaPath;
    const auto motionAssets = [&] {
        QSet<QString> paths;
        for (const auto &entry : media.assets()) {
            const auto asset = entry.toMap();
            const auto path = QUrl(asset["source"].toString()).toLocalFile();
            if (asset["kind"] == "video"
                && path.startsWith(directory.path() + "/template-assets/motion/")) {
                paths.insert(path);
            }
        }
        return paths;
    };
    const auto motionPaths = motionAssets();
    if (motionPaths.size() != 12) {
        qCritical() << "Expected twelve independently reusable motion backgrounds";
        return 16;
    }
    QSet<QString> pexelsPaths;
    for (const auto &entry : media.assets()) {
        const auto asset = entry.toMap();
        const auto path = QUrl(asset["source"].toString()).toLocalFile();
        if (path.startsWith(directory.path() + "/template-assets/pexels/")) {
            QFile video(path);
            if (asset["kind"] != "video" || !video.open(QIODevice::ReadOnly)
                || video.read(12).mid(4, 4) != "ftyp") {
                qCritical() << "Invalid bundled Pexels background:" << path;
                return 20;
            }
            pexelsPaths.insert(path);
        }
    }
    if (pexelsPaths.size() != 5) {
        qCritical() << "Expected five independently reusable Pexels video backgrounds";
        return 21;
    }
    for (const auto &path : motionPaths) {
        QFile video(path);
        if (!video.open(QIODevice::ReadOnly) || video.read(12).mid(4, 4) != "ftyp") {
            return 17;
        }
    }
    const auto motionPath = *motionPaths.cbegin();
    QFile motionFile(motionPath);
    if (!motionFile.open(QIODevice::ReadOnly)) {
        return 18;
    }
    const auto motionHash
        = QCryptographicHash::hash(motionFile.readAll(), QCryptographicHash::Sha256);
    motionFile.close();
    if (!motionFile.open(QIODevice::WriteOnly) || motionFile.write("damaged") != 7) {
        return 19;
    }
    motionFile.close();
    QSet<QString> worshipAssets;
    int worshipLayouts = 0;
    for (const auto &value : store.layouts()) {
        const auto definition = value.toMap();
        if (!TemplateDefinition::validate(definition, &error)
            || !TemplateDefinition::missingMedia(definition).isEmpty()) {
            qCritical() << definition["name"] << error;
            return 2;
        }
        const auto preview = store.preview(definition["id"].toString());
        if (!preview["error"].toString().isEmpty() || preview["slides"].toList().isEmpty()) {
            qCritical() << "Preset preview failed:" << definition["name"] << preview["error"];
            return 3;
        }
        if (definition["id"].toString().startsWith("preset-worship-")) {
            ++worshipLayouts;
            const auto fill = definition["slide"].toMap()["backgroundFill"].toMap();
            const auto path = QUrl(fill["source"].toString()).toLocalFile();
            QImageReader reader(path);
            const auto image = reader.read();
            if (fill["type"] != "image" || image.size() != QSize(1920, 1080)) {
                qCritical() << "Offline worship background failed to decode:" << path;
                return 11;
            }
            // Sample the decoded artwork, including its brightest edges and footer regions.
            const auto luminance = [](const QColor &color) {
                const auto linear = [](double value) {
                    return value <= 0.04045 ? value / 12.92
                                            : std::pow((value + 0.055) / 1.055, 2.4);
                };
                return 0.2126 * linear(color.redF()) + 0.7152 * linear(color.greenF())
                    + 0.0722 * linear(color.blueF());
            };
            const auto foreground = luminance(QColor("#F8F5EF"));
            for (int y = 0; y < image.height(); y += 8) {
                for (int x = 0; x < image.width(); x += 8) {
                    const auto color = image.pixelColor(x, y);
                    if (color.alpha() != 255
                        || (foreground + 0.05) / (luminance(color) + 0.05) < 4.5) {
                        qCritical() << "Worship text contrast below 4.5:1:" << path << x << y;
                        return 12;
                    }
                }
            }
            worshipAssets.insert(path);
        }
        for (const auto &element : definition["slide"].toMap()["elements"].toList()) {
            const auto layer = element.toMap();
            if (layer["kind"] == "image") {
                const auto path = QUrl(layer["source"].toString()).toLocalFile();
                QImageReader reader(path);
                if (!reader.canRead()) {
                    qCritical() << "Unreadable template asset:" << path;
                    return 4;
                }
                mediaPath = path;
            }
        }
    }
    if (worshipLayouts != 8 || worshipAssets.size() != 4) {
        return 13;
    }
    const auto worshipPath = *worshipAssets.cbegin();
    QFile damaged(worshipPath);
    if (!damaged.open(QIODevice::WriteOnly) || damaged.write("damaged") != 7) {
        return 14;
    }
    damaged.close();
    const auto worship = store.layout("preset-worship-stillwater-lyrics");
    if (store
            .saveTemplate(
                "My Stillwater", "song", worship["slide"].toMap(), worship["id"].toString())
            .isEmpty()) {
        return 15;
    }
    auto original = store.layout("preset-selected-a01");
    auto customized = original["slide"].toMap();
    customized["background"] = "#F1EADD";
    if (store.saveTemplate("My welcome", "presentation", customized, original["id"].toString())
            .isEmpty()) {
        return 5;
    }
    // Startup restores bundled files but preserves saved designs and their revisions.
    if (!QFile::remove(mediaPath) || !install(store, &media, directory.path()).isEmpty()
        || !QFile::exists(mediaPath) || store.layouts().size() != 41
        || motionAssets() != motionPaths || !motionFile.open(QIODevice::ReadOnly)
        || QCryptographicHash::hash(motionFile.readAll(), QCryptographicHash::Sha256) != motionHash
        || !QImageReader(worshipPath).canRead()
        || store.layout("preset-worship-stillwater-lyrics")["name"] != "My Stillwater"
        || store.layout("preset-selected-a01")["name"] != "My welcome"
        || store.layout("preset-selected-a01")["revision"].toInt() != 2) {
        return 6;
    }
    auto incompatible = TemplateDefinition::starter("presentation");
    auto slide = incompatible["slide"].toMap();
    auto layers = slide["elements"].toList();
    auto layer = layers[0].toMap();
    layer["binding"] = "Primary lyrics";
    layers[0] = layer;
    slide["elements"] = layers;
    incompatible["slide"] = slide;
    if (TemplateDefinition::validate(incompatible, &error)
        || TemplateDefinition::supports(original, "song", false, &error)
        || !presentations.presentations().isEmpty()) {
        return 7;
    }
    // Retirement only touches the former Meadow/Garden pack, not this collection.
    auto legacy = TemplateDefinition::starter("presentation");
    legacy["id"] = "preset-meadow-untouched";
    if (!store.installPreset(legacy)) {
        return 8;
    }
    legacy["id"] = "preset-garden-edited";
    if (!store.installPreset(legacy)
        || store
            .saveTemplate(
                "My old design", "presentation", legacy["slide"].toMap(), legacy["id"].toString())
            .isEmpty()
        || !store.retireLegacyPresets() || store.layouts().size() != 42
        || !store.layout("preset-meadow-untouched").isEmpty()
        || store.layout("preset-garden-edited")["name"] != "My old design"
        || store.layout("preset-selected-a01")["name"] != "My welcome" || !QFile::exists(mediaPath)
        || !store.retireLegacyPresets() || store.layouts().size() != 42) {
        return 9;
    }
    qInfo() << "Template collections passed: 37 presets, offline assets and fonts, "
               "content bindings, previews, repeatable installation, media repair, "
               "worship background contrast, twelve motion assets, edit preservation and legacy "
               "retirement.";
    return 0;
}

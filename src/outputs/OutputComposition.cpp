#include "DefaultImage.h"
#include "OutputManager.h"
#include <cmath>
#include <QColor>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMimeDatabase>
#include <QSet>
#include <QSettings>
#include <QUuid>

// Background ownership belongs to the live session, never the saved slide. Its
// layer IDs remain stable across lyric cues so the video decoder is retained.
void OutputManager::setCompositionEnabled(bool enabled) {
    if (m_compositionEnabled == enabled) {
        return;
    }
    finishTransition();
    if (enabled && m_compositionBackground.isEmpty()) {
        useSlideBackground();
    }
    m_compositionEnabled = enabled;
    emit liveChanged();
    emit stateChanged();
}

void OutputManager::useSlideBackground() {
    const auto slide = liveSlide();
    QVariantList layers;
    for (const auto &value : slide.value("elements").toList()) {
        auto layer = value.toMap();
        if (layer["compositionRole"] == "decoration"
            || (layer["kind"] != "image" && layer["kind"] != "video")) {
            continue;
        }
        layer["uid"] = "composition-" + QUuid::createUuid().toString(QUuid::WithoutBraces);
        layer["muted"] = true;
        layer["loop"] = true;
        layers.append(layer);
    }
    finishTransition();
    m_compositionBackground = { { "name", slide.value("name", "Black") },
        { "background", slide.value("background", "#000000") },
        { "backgroundFill", slide.value("backgroundFill", QVariantMap {}) },
        { "ambientOpacity", liveCount() ? liveAmbientOpacity() : 0 }, { "elements", layers } };
    emit liveChanged();
    emit stateChanged();
}

bool OutputManager::setCompositionBackground(const QVariantMap &asset) {
    const auto source = QUrl(asset.value("source").toString());
    QVariantList layers;
    QString name = "Black";
    if (!source.isEmpty()) {
        const auto kind = asset.value("kind").toString();
        const auto mime = QMimeDatabase().mimeTypeForFile(source.toLocalFile()).name();
        if (!source.isLocalFile() || !QFileInfo(source.toLocalFile()).isFile()
            || (kind != "image" && kind != "video") || !mime.startsWith(kind + "/")) {
            m_status = "Choose an available image or video from the media library";
            emit stateChanged();
            return false;
        }
        // Selecting the current cue is idempotent: do not restart its video.
        const auto existing = m_compositionBackground["elements"].toList();
        if (existing.size() == 1 && existing.first().toMap()["source"] == source.toString()) {
            return true;
        }
        auto layer = DefaultImage::layer(source.toString(), "cover");
        layer["uid"] = "composition-" + QUuid::createUuid().toString(QUuid::WithoutBraces);
        layer["kind"] = kind;
        layers.append(layer);
        name = asset.value("name", QFileInfo(source.toLocalFile()).fileName()).toString().left(200);
    }
    finishTransition();
    m_compositionBackground = { { "name", name }, { "background", "#000000" },
        { "backgroundFill", QVariantMap {} }, { "ambientOpacity", 0 }, { "elements", layers } };
    emit liveChanged();
    emit stateChanged();
    return true;
}

void OutputManager::setCompositionMotion(const QString &motion) {
    if (!QStringList { "cut", "fade", "push-up", "zoom-in" }.contains(motion)
        || m_compositionMotion == motion) {
        return;
    }
    m_compositionMotion = motion;
    emit stateChanged();
}

void OutputManager::setCompositionDuration(int duration) {
    const int bounded = qBound(150, duration, 1500);
    if (m_compositionDuration != bounded) {
        m_compositionDuration = bounded;
        emit stateChanged();
    }
}

QVariantMap OutputManager::compositionTextStyle() const {
    if (m_compositionTextPreset.startsWith("custom-text-")) {
        return m_activeTextStyle;
    }
    if (m_compositionTextPreset == "original") {
        return {};
    }
    const bool dark = m_compositionTextPreset == "dark";
    return { { "readabilityColor", dark ? "#181818" : "#FFFFFF" }, { "readabilityShadow", !dark },
        { "readabilityOutlineWidth", m_compositionTextPreset == "outline" ? 2.0 : 0.0 },
        { "readabilityBacking",
            m_compositionTextPreset == "backing" ? "#B3000000" : "transparent" },
        { "readabilityDim", m_compositionTextPreset == "dimmed" ? 0.5 : 0.0 } };
}

QVariantMap OutputManager::validatedTextStyle(const QVariantMap &style) {
    if (style.size() > 24 || !style.contains("readabilityColor")) {
        return {};
    }
    QVariantMap result;
    const QVariantMap colors { { "readabilityColor", "#FFFFFF" },
        { "readabilityOutlineColor", "#101010" }, { "readabilityShadowColor", "#000000" },
        { "readabilityBacking", "transparent" } };
    for (auto it = colors.begin(); it != colors.end(); ++it) {
        const auto input = style.value(it.key(), it.value()).toString();
        const QColor color(input);
        if (input.size() > 32 || !color.isValid()) {
            return {};
        }
        result[it.key()] = color.name(QColor::HexArgb);
    }
    const QVariantMap numbers { { "readabilityOutlineWidth", QVariantList { 0.0, 0.0, 12.0 } },
        { "readabilityDim", QVariantList { 0.0, 0.0, 0.85 } },
        { "readabilityShadowOpacity", QVariantList { 0.9, 0.0, 1.0 } },
        { "readabilityShadowBlur", QVariantList { 0.35, 0.0, 1.0 } },
        { "readabilityShadowOffset", QVariantList { 3.0, 0.0, 20.0 } } };
    for (auto it = numbers.begin(); it != numbers.end(); ++it) {
        const auto bounds = it.value().toList();
        bool ok = false;
        const double value = style.value(it.key(), bounds[0]).toDouble(&ok);
        if (!ok || !std::isfinite(value) || value < bounds[1].toDouble()
            || value > bounds[2].toDouble()) {
            return {};
        }
        result[it.key()] = value;
    }
    if (style.contains("readabilityFontSize")) {
        bool ok = false;
        const double size = style["readabilityFontSize"].toDouble(&ok);
        if (!ok || !std::isfinite(size) || size < 8 || size > 400) {
            return {};
        }
        result["readabilityFontSize"] = size;
    }
    if (style.contains("readabilityFontFamily")) {
        const auto family = style["readabilityFontFamily"].toString().trimmed();
        if (family.isEmpty() || family.size() > 200) {
            return {};
        }
        result["readabilityFontFamily"] = family;
    }
    for (const auto &key : { "readabilityBold", "readabilityItalic", "readabilityUnderline" }) {
        if (style.contains(key)) {
            result[key] = style[key].toBool();
        }
    }
    if (style.contains("layerStyles")) {
        const auto layers = style["layerStyles"].toList();
        if (layers.size() > 128) {
            return {};
        }
        QVariantList validated;
        QSet<QString> identities;
        for (const auto &value : layers) {
            const auto layer = value.toMap();
            const auto binding = layer["binding"].toString();
            const int index = layer.value("index", -1).toInt(),
                      occurrence = layer.value("occurrence", -1).toInt();
            const auto identity = binding.isEmpty() || binding == "None"
                ? QString("index:%1").arg(index)
                : binding + ":" + QString::number(occurrence);
            if (index < 0 || index > 127 || occurrence < 0 || occurrence > 127
                || binding.size() > 80 || identities.contains(identity)) {
                return {};
            }
            identities.insert(identity);
            const auto attrs = layer["attributes"].toMap();
            QVariantMap geometry;
            for (const auto &key : { "x", "y", "width", "height" }) {
                bool ok = false;
                const double number = attrs.value(key).toDouble(&ok);
                const double max = QString(key) == "x" || QString(key) == "width" ? 1920 : 1080;
                const double min = QString(key) == "width" || QString(key) == "height" ? 1 : 0;
                if (!ok || !std::isfinite(number) || number < min || number > max) {
                    return {};
                }
                geometry[key] = number;
            }
            if (geometry["x"].toDouble() + geometry["width"].toDouble() > 1920.01
                || geometry["y"].toDouble() + geometry["height"].toDouble() > 1080.01) {
                return {};
            }
            const auto alignment = attrs.value("alignment", "left").toString();
            const auto vertical = attrs.value("verticalAlignment", "top").toString();
            if (!QStringList { "left", "center", "right", "justify" }.contains(alignment)
                || !QStringList { "top", "center", "bottom" }.contains(vertical)) {
                return {};
            }
            geometry["alignment"] = alignment;
            geometry["verticalAlignment"] = vertical;
            auto appearance = layer["style"].toMap();
            appearance.remove("layerStyles");
            appearance = validatedTextStyle(appearance);
            if (appearance.isEmpty()) {
                return {};
            }
            validated.append(QVariantMap { { "binding", binding }, { "index", index },
                { "occurrence", occurrence }, { "name", layer["name"].toString().left(80) },
                { "attributes", geometry }, { "style", appearance } });
        }
        result["layerStyles"] = validated;
    }
    result["readabilityShadow"] = style.value("readabilityShadow", true).toBool();
    return result;
}

void OutputManager::loadTextPresets() {
    const auto bytes = QSettings().value("appearance/textPresets").toByteArray();
    if (bytes.size() > 1024 * 1024) {
        return;
    }
    for (const auto &value : QJsonDocument::fromJson(bytes).array()) {
        auto entry = value.toObject().toVariantMap();
        const auto id = entry["value"].toString();
        const auto name = entry["text"].toString().trimmed().left(80);
        const auto style = validatedTextStyle(entry["style"].toMap());
        if (!id.startsWith("custom-text-") || QUuid(id.mid(12)).isNull() || name.isEmpty()
            || style.isEmpty()) {
            continue;
        }
        bool duplicate = false;
        for (const auto &existing : m_customTextPresets) {
            duplicate |= existing.toMap()["value"] == id;
        }
        if (duplicate) {
            continue;
        }
        m_customTextPresets.append(
            QVariantMap { { "value", id }, { "text", name }, { "style", style }, { "custom", true },
                { "help", "Saved layer style · Edit to customise or make a copy." } });
        if (m_customTextPresets.size() >= 100) {
            break;
        }
    }
}

QVariantList OutputManager::compositionTextPresets() const {
    QVariantList result { QVariantMap { { "text", "Original" }, { "value", "original" },
                              { "help", "Keep the template's authored text colours." } },
        QVariantMap { { "text", "White with shadow" }, { "value", "white" },
            { "help", "For dark backgrounds and gentle motion." } },
        QVariantMap { { "text", "Dark text" }, { "value", "dark" },
            { "help", "For light gradients, pastels and white backgrounds." } },
        QVariantMap { { "text", "White outline" }, { "value", "outline" },
            { "help", "A dark outline separates words from busy footage." } },
        QVariantMap { { "text", "Shaded text box" }, { "value", "backing" },
            { "help", "Dark translucent backing behind each text box." } },
        QVariantMap { { "text", "Dimmed background" }, { "value", "dimmed" },
            { "help", "White text over a background darkened by 50%." } } };
    result += m_customTextPresets;
    bool found = false;
    for (const auto &value : result) {
        found |= value.toMap()["value"] == m_compositionTextPreset;
    }
    if (!found && !m_activeTextStyle.isEmpty()) {
        result.append(
            QVariantMap { { "text", "Recovered layer style" }, { "value", m_compositionTextPreset },
                { "help", "Recovered session appearance. Save a copy to keep it." } });
    }
    return result;
}

void OutputManager::setCompositionTextPreset(const QString &preset) {
    if (preset == m_compositionTextPreset) {
        return;
    }
    QVariantMap style;
    bool valid
        = QStringList { "original", "white", "dark", "outline", "backing", "dimmed" }.contains(
            preset);
    for (const auto &value : m_customTextPresets) {
        const auto entry = value.toMap();
        if (entry["value"] == preset) {
            valid = true;
            style = entry["style"].toMap();
            break;
        }
    }
    if (!valid) {
        return;
    }
    finishTransition();
    m_compositionTextPreset = preset;
    m_activeTextStyle = style;
    emit liveChanged();
    emit stateChanged();
}

QString OutputManager::saveTextPreset(
    const QString &name, const QVariantMap &input, const QString &id) {
    const auto title = name.trimmed().left(80);
    const auto style = validatedTextStyle(input);
    int index = -1;
    for (int i = 0; i < m_customTextPresets.size(); ++i) {
        if (m_customTextPresets[i].toMap()["value"] == id) {
            index = i;
        }
    }
    if (title.isEmpty() || style.isEmpty() || (!id.isEmpty() && index < 0)
        || (index < 0 && m_customTextPresets.size() >= 100)) {
        m_status = "Enter a name and valid text settings (up to 100 saved presets)";
        emit stateChanged();
        return {};
    }
    const auto key
        = index >= 0 ? id : "custom-text-" + QUuid::createUuid().toString(QUuid::WithoutBraces);
    const QVariantMap entry { { "text", title }, { "value", key }, { "style", style },
        { "custom", true }, { "help", "Saved layer style · Edit to customise or make a copy." } };
    const auto before = m_customTextPresets;
    if (index < 0) {
        m_customTextPresets.append(entry);
    } else {
        m_customTextPresets[index] = entry;
    }
    if (QJsonDocument::fromVariant(m_customTextPresets).toJson(QJsonDocument::Compact).size()
        > 1024 * 1024) {
        m_customTextPresets = before;
        m_status = "Layer style library is full. Remove an unused style and try again";
        emit stateChanged();
        return {};
    }
    QSettings settings;
    settings.setValue("appearance/textPresets",
        QJsonDocument::fromVariant(m_customTextPresets).toJson(QJsonDocument::Compact));
    settings.sync();
    if (settings.status() != QSettings::NoError) {
        m_customTextPresets = before;
        m_status = "Could not save layer styles on this computer";
        emit stateChanged();
        return {};
    }
    if (m_compositionTextPreset == key) {
        finishTransition();
        m_activeTextStyle = style;
        emit liveChanged();
    }
    emit stateChanged();
    return key;
}

bool OutputManager::deleteTextPreset(const QString &id) {
    int index = -1;
    for (int i = 0; i < m_customTextPresets.size(); ++i) {
        if (m_customTextPresets[i].toMap()["value"] == id) {
            index = i;
        }
    }
    if (index < 0) {
        return false;
    }
    const auto before = m_customTextPresets;
    m_customTextPresets.removeAt(index);
    QSettings settings;
    settings.setValue("appearance/textPresets",
        QJsonDocument::fromVariant(m_customTextPresets).toJson(QJsonDocument::Compact));
    settings.sync();
    if (settings.status() != QSettings::NoError) {
        m_customTextPresets = before;
        m_status = "Could not remove the saved layer style";
        emit stateChanged();
        return false;
    }
    if (m_compositionTextPreset == id) {
        setCompositionTextPreset("original");
    }
    emit stateChanged();
    return true;
}

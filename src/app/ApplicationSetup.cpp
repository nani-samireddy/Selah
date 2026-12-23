#include "ApplicationSetup.h"
#include <QFontDatabase>
#include <QGuiApplication>
#include <QSettings>
#include <QStandardPaths>
#include <QStyleHints>

void ApplicationSetup::prepareGraphicsEnvironment() {
    // Grayscale glyph filtering keeps transparent NDI text free of LCD color fringes.
    qputenv("QSG_DISTANCEFIELD_ANTIALIASING", "gray");
}

void ApplicationSetup::configure(QGuiApplication &app) {
    app.setOrganizationName("ChurchDeck");
    // Keep the established storage/settings namespace across the Selah rename.
    app.setApplicationName("Church Deck");
    app.setApplicationDisplayName("Selah");
    app.setApplicationVersion(SELAH_VERSION);
    if (app.arguments().contains("--composition-smoke")) {
        app.setApplicationName("Selah Composition Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--standby-smoke")) {
        app.setApplicationName("Selah Standby Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--screenshot")) {
        app.setApplicationName("Church Deck Capture");
    }
    if (app.arguments().contains("--remote-demo") || app.arguments().contains("--template-smoke")
        || app.arguments().contains("--program-smoke")
        || app.arguments().contains("--template-presets-smoke")
        || app.arguments().contains("--content-smoke") || app.arguments().contains("--media-smoke")
        || app.arguments().contains("--routing-smoke") || app.arguments().contains("--ndi-smoke")
        || app.arguments().contains("--physical-smoke")
        || app.arguments().contains("--self-test")) {
        app.setApplicationName("Church Deck Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--workspace-demo")
        || app.arguments().contains("--workspace-smoke")) {
        app.setApplicationName("Church Deck UX Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--self-test")) {
        app.setApplicationName("Church Deck Unit Verification");
    }
    if (app.arguments().contains("--template-presets-smoke")) {
        app.setApplicationName("Church Deck Template Presets Verification");
    }
    if (app.arguments().contains("--present-smoke")) {
        app.setApplicationName("Church Deck Present Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--background-smoke")) {
        app.setApplicationName("Church Deck Background Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--update-setup-smoke")) {
        app.setApplicationName("Church Deck Update Setup Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--ai-smoke")) {
        app.setApplicationName("Church Deck AI Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--quick-add-smoke")) {
        app.setApplicationName("Church Deck Quick Add Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--text-fit-smoke")) {
        app.setApplicationName("Church Deck Text Fit Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--resize-smoke")) {
        app.setApplicationName("Church Deck Resize Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--font-preview-smoke")) {
        app.setApplicationName("Church Deck Font Preview Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--transition-smoke")) {
        app.setApplicationName("Church Deck Transition Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--output-ux-smoke")) {
        app.setApplicationName("Church Deck Output UX Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--program-browser-smoke")) {
        app.setApplicationName("Church Deck Program Browser Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--menu-smoke")) {
        app.setApplicationName("Church Deck Menu Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--dual-scripture-smoke")) {
        app.setApplicationName("Church Deck Dual Scripture Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    if (app.arguments().contains("--bible-import-smoke")) {
        app.setApplicationName("Church Deck Bible Import Verification");
        QStandardPaths::setTestModeEnabled(true);
    }
    // Match native caption controls to the persisted appearance before the first
    // window is created. QML keeps the scheme in sync for subsequent toggles.
    const auto appearance = QSettings().value("Appearance/theme", "dark").toString();
    app.styleHints()->setColorScheme(appearance == "light" ? Qt::ColorScheme::Light
            : appearance == "system"                       ? Qt::ColorScheme::Unknown
                                                           : Qt::ColorScheme::Dark);
}

void ApplicationSetup::registerBundledFonts() {
    for (const auto &font :
        { "cardo/Cardo-Regular.ttf", "cardo/Cardo-Bold.ttf", "prompt/Prompt-Bold.ttf",
            "public-sans/PublicSans[wght].ttf", "freckle-face/FreckleFace-Regular.ttf",
            "selah-collection/cormorantgaramond/CormorantGaramond[wght].ttf",
            "selah-collection/cormorantgaramond/CormorantGaramond-Italic[wght].ttf",
            "selah-collection/anticdidone/AnticDidone-Regular.ttf",
            "selah-collection/bebasneue/BebasNeue-Regular.ttf",
            "selah-collection/allura/Allura-Regular.ttf",
            "selah-collection/patrickhand/PatrickHand-Regular.ttf",
            "selah-collection/barlowcondensed/BarlowCondensed-SemiBold.ttf",
            "selah-collection/lato/Lato-Regular.ttf", "selah-collection/lato/Lato-Bold.ttf" }) {
        QFontDatabase::addApplicationFont(":/qt/qml/ChurchDeck/assets/fonts/" + QString(font));
    }
    QFontDatabase::addApplicationFont(":/qt/qml/ChurchDeck/assets/fonts/Inter.ttf");
    QFontDatabase::addApplicationFont(":/qt/qml/ChurchDeck/assets/fonts/NotoSansTelugu.ttf");
    QFontDatabase::addApplicationFont(":/qt/qml/ChurchDeck/assets/fonts/NotoSansDevanagari.ttf");
    QFontDatabase::addApplicationFallbackFontFamily(QChar::Script_Telugu, "Noto Sans Telugu");
    QFontDatabase::addApplicationFallbackFontFamily(
        QChar::Script_Devanagari, "Noto Sans Devanagari");
}

#pragma once
#include "NdiController.h"
#include <QPointer>
#include <QQuickImageProvider>

// Sample the sender's completed readback rather than rendering/decoding another
// NDI scene. Synchronous QML image requests and NdiController run on the GUI thread.
class NdiPreviewProvider final : public QQuickImageProvider {
public:
    explicit NdiPreviewProvider(NdiController *sender)
        : QQuickImageProvider(QQuickImageProvider::Image)
        , m_sender(sender) { }

    QImage requestImage(const QString &, QSize *size, const QSize &requestedSize) override {
        auto frame = m_sender && m_sender->active() ? m_sender->lastFrame() : QImage();
        if (frame.isNull()) {
            frame = QImage(1, 1, QImage::Format_ARGB32_Premultiplied);
            frame.fill(Qt::transparent);
        }
        if (size) {
            *size = frame.size();
        }
        const auto target
            = requestedSize.isValid() ? requestedSize.boundedTo(QSize(960, 540)) : QSize(640, 360);
        return frame.scaled(target, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    }

private:
    QPointer<NdiController> m_sender;
};

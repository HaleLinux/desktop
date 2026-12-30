#include "shadow.h"

#include <QHash>
#include <QImage>
#include <QPainter>

#include <cmath>
#include <vector>

namespace
{
constexpr int Reach = 46; // how far the shadow goes
constexpr int Drop = 16; // how far it lies below the window

// Softens in one direction and turns the picture on its side, so that calling it twice does both.
std::vector<float> softened(const std::vector<float> &from, int size, const std::vector<float> &weights)
{
    const int reach = int(weights.size()) - 1;
    std::vector<float> to(from.size());
    for (int y = 0; y < size; ++y) {
        for (int x = 0; x < size; ++x) {
            float sum = 0;
            for (int i = -reach; i <= reach; ++i) {
                if (x + i >= 0 && x + i < size) {
                    sum += from[y * size + x + i] * weights[std::abs(i)];
                }
            }
            to[x * size + y] = sum;
        }
    }
    return to;
}

QImage drawn(int size, qreal radius, const QColor &colour)
{
    const QRectF body = QRectF(0, 0, size, size).adjusted(Reach, Reach, -Reach, -Reach);
    QImage mask(size, size, QImage::Format_Alpha8);
    mask.fill(Qt::transparent);
    QPainter painter(&mask);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setPen(Qt::NoPen);
    painter.setBrush(Qt::black);
    painter.drawRoundedRect(body, radius, radius);
    painter.end();

    std::vector<float> weights(Reach + 1);
    float sum = 0;
    for (int i = 0; i <= Reach; ++i) {
        weights[i] = std::exp(-0.5f * i * i / std::pow(Reach / 2.4f, 2.0f));
        sum += i ? 2 * weights[i] : weights[i];
    }
    for (float &weight : weights) {
        weight /= sum;
    }
    std::vector<float> plane(size_t(size) * size);
    for (int y = 0; y < size; ++y) {
        for (int x = 0; x < size; ++x) {
            plane[y * size + x] = mask.constScanLine(y)[x] / 255.0f;
        }
    }
    plane = softened(softened(plane, size, weights), size, weights);

    QImage image(size, size, QImage::Format_ARGB32_Premultiplied);
    for (int y = 0; y < size; ++y) {
        auto line = reinterpret_cast<QRgb *>(image.scanLine(y));
        for (int x = 0; x < size; ++x) {
            line[x] = qPremultiply(qRgba(colour.red(), colour.green(), colour.blue(), int(std::lround(plane[y * size + x] * colour.alphaF() * 255))));
        }
    }
    // Nothing of it under the window, or it would show through one that is not solid.
    painter.begin(&image);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setCompositionMode(QPainter::CompositionMode_DestinationOut);
    painter.setPen(Qt::NoPen);
    painter.setBrush(Qt::black);
    painter.drawRoundedRect(body.translated(0, -Drop).adjusted(1, 1, -1, -1), radius, radius);
    return image;
}
}

std::shared_ptr<KDecoration3::DecorationShadow> shadowFor(qreal radius, const QColor &colour)
{
    static QHash<std::pair<int, QRgb>, std::weak_ptr<KDecoration3::DecorationShadow>> known;
    std::weak_ptr<KDecoration3::DecorationShadow> &place = known[{int(std::lround(radius * 4)), colour.rgba()}];
    if (auto shadow = place.lock()) {
        return shadow;
    }
    // Corners, and one pixel between them that is drawn out to the length of the window.
    const int inside = 2 * (Reach + int(std::ceil(radius)) + Drop) + 1;
    const int size = inside + 2 * Reach;
    auto shadow = std::make_shared<KDecoration3::DecorationShadow>();
    shadow->setPadding(QMarginsF(Reach, Reach - Drop, Reach, Reach + Drop));
    shadow->setInnerShadowRect(QRectF(size / 2, size / 2, 1, 1));
    shadow->setShadow(drawn(size, radius, colour));
    place = shadow;
    return shadow;
}

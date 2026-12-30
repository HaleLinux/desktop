#include "frame.h"
#include "button.h"
#include "shadow.h"

#include <KConfigGroup>
#include <KDecoration3/DecorationSettings>
#include <KDecoration3/ScaleHelpers>
#include <KPluginFactory>
#include <KSharedConfig>

#include <QPainter>
#include <QPainterPath>

K_PLUGIN_FACTORY_WITH_JSON(FrameFactory, "frame.json", registerPlugin<Frame>();)

using KDecoration3::BorderOutline;
using KDecoration3::BorderRadius;
using KDecoration3::ColorGroup;
using KDecoration3::ColorRole;
using KDecoration3::DecoratedWindow;
using KDecoration3::DecorationSettings;

namespace
{
constexpr qreal Grip = 5; // at the edges of the title line and around the window: here the pointer changes its size
}

QColor mixed(const QColor &over, const QColor &under, qreal share)
{
    const auto part = [share](int a, int b) {
        return int(std::lround(a * share + b * (1 - share)));
    };
    return QColor(part(over.red(), under.red()), part(over.green(), under.green()), part(over.blue(), under.blue()));
}

QColor readableOn(const QColor &ground)
{
    const auto light = [](qreal c) {
        return c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4);
    };
    const qreal all = 0.2126 * light(ground.redF()) + 0.7152 * light(ground.greenF()) + 0.0722 * light(ground.blueF());
    return all > 0.18 ? mixed(Qt::black, ground, 0.86) : mixed(Qt::white, ground, 0.94);
}

Frame::Frame(QObject *parent, const QVariantList &args)
    : Decoration(parent, args)
{
}

bool Frame::init()
{
    DecoratedWindow *w = window();
    const auto redraw = [this] {
        update();
    };
    for (auto signal : {&DecoratedWindow::widthChanged, &DecoratedWindow::heightChanged}) {
        connect(w, signal, this, &Frame::arrange);
    }
    for (auto signal : {&DecoratedWindow::maximizedChanged, &DecoratedWindow::maximizedHorizontallyChanged,
                        &DecoratedWindow::maximizedVerticallyChanged, &DecoratedWindow::shadedChanged}) {
        connect(w, signal, this, [this] { dress(); arrange(); });
    }
    connect(w, &DecoratedWindow::adjacentScreenEdgesChanged, this, [this] { dress(); arrange(); });
    connect(w, &DecoratedWindow::nextScaleChanged, this, [this] { dress(); arrange(); });
    connect(w, &DecoratedWindow::activeChanged, this, &Frame::dress);
    connect(w, &DecoratedWindow::paletteChanged, this, &Frame::dress);
    connect(w, &DecoratedWindow::captionChanged, this, redraw);

    const DecorationSettings *s = settings().get();
    connect(s, &DecorationSettings::reconfigured, this, &Frame::read);
    connect(s, &DecorationSettings::fontChanged, this, redraw);
    connect(s, &DecorationSettings::decorationButtonsLeftChanged, this, &Frame::makeButtons);
    connect(s, &DecorationSettings::decorationButtonsRightChanged, this, &Frame::makeButtons);
    read();
    makeButtons();
    return true;
}

void Frame::read()
{
    const KConfigGroup group(KSharedConfig::openConfig(QStringLiteral("kwinrc")), QStringLiteral("HaleFrame"));
    m_shape = &Shape::named(group.readEntry("Shape", QString()));
    m_radius = std::clamp(group.readEntry("Radius", m_shape->radius), 0.0, 28.0);
    dress();
    arrange();
}

qreal Frame::scale() const
{
    return window()->nextScale();
}

qreal Frame::snapped(qreal value) const
{
    return KDecoration3::snapToPixelGrid(value, scale());
}

bool Frame::active() const
{
    return window()->isActive();
}

QColor Frame::ground() const
{
    return window()->palette().color(QPalette::Active, QPalette::Window);
}

QColor Frame::ink() const
{
    const QColor full = window()->palette().color(QPalette::Active, QPalette::WindowText);
    return active() ? full : mixed(full, ground(), 0.66);
}

QColor Frame::accent() const
{
    // Not that of the selection, which Hale keeps quiet: links have the accent in its full strength.
    return window()->palette().color(QPalette::Active, QPalette::Link);
}

QColor Frame::red() const
{
    return window()->color(ColorGroup::Warning, ColorRole::Foreground);
}

BorderRadius Frame::corners() const
{
    // A corner is round only where neither of its two edges lies at the edge of the screen.
    const Qt::Edges at = window()->adjacentScreenEdges();
    const bool upright = window()->isMaximizedVertically(), across = window()->isMaximizedHorizontally();
    const bool left = across || (at & Qt::LeftEdge), right = across || (at & Qt::RightEdge);
    const bool top = upright || (at & Qt::TopEdge), bottom = upright || (at & Qt::BottomEdge);
    const auto corner = [this](bool square) {
        return square ? 0.0 : snapped(m_radius);
    };
    return BorderRadius(corner(top || left), corner(top || right), corner(bottom || right), corner(bottom || left));
}

// What KWin does itself: how much room the frame takes, the round corners, the line around it and the shadow.
void Frame::dress()
{
    const BorderRadius round = corners();
    const bool whole = window()->isMaximized();
    const QColor text = window()->palette().color(QPalette::Active, QPalette::WindowText);
    setState([&](KDecoration3::DecorationState *state) {
        state->setBorders(QMarginsF(0, snapped(m_shape->height), 0, 0));
        state->setBorderRadius(round);
        QColor line = text;
        line.setAlphaF(active() ? 0.16 : 0.11);
        state->setBorderOutline(whole ? BorderOutline() : BorderOutline(std::max(1.0, std::round(scale())) / scale(), line, round));
    });
    setResizeOnlyBorders(whole ? QMarginsF() : QMarginsF(2 * Grip, 0, 2 * Grip, 2 * Grip));
    setOpaque(round == BorderRadius());

    const bool night = ground().lightnessF() < text.lightnessF();
    QColor dark = mixed(night ? ground() : text, Qt::black, 0.45);
    dark.setAlphaF((night ? 0.62 : 0.34) * (active() ? 1 : 0.55));
    setShadow(whole ? nullptr : shadowFor(m_radius, dark));
    update();
}

void Frame::makeButtons()
{
    qDeleteAll(m_left);
    qDeleteAll(m_right);
    const auto make = [this](const QList<KDecoration3::DecorationButtonType> &types) {
        QList<Button *> all;
        for (const auto type : types) {
            all << new Button(type, this);
            connect(all.last(), &Button::visibilityChanged, this, &Frame::arrange);
        }
        return all;
    };
    m_left = make(settings()->decorationButtonsLeft());
    m_right = make(settings()->decorationButtonsRight());
    arrange();
}

// Puts the buttons of one side behind each other, from 0 on, and says how wide they are together.
qreal Frame::placeSide(const QList<Button *> &side, QList<QRectF> &capsules)
{
    constexpr qreal pad = 3, apart = 10;
    const qreal height = snapped(m_shape->height);
    qreal x = 0, from = -1;
    const auto close = [&] {
        if (from >= 0) {
            x += pad;
            const qreal high = m_shape->face + 2 * 4;
            capsules << QRectF(from, (height - high) / 2, x - from, high);
            x += apart;
            from = -1;
        }
    };
    for (Button *button : side) {
        if (!button->isVisible()) {
            continue;
        }
        button->first = false;
        if (m_shape->capsule && button->bare()) {
            close();
        } else if (m_shape->capsule && from < 0) {
            from = x;
            x += pad;
            button->first = true;
        }
        button->place = QRectF(x, 0, button->width(), height);
        x += button->width();
    }
    const bool open = from >= 0;
    close();
    return open ? x - apart : x;
}

void Frame::placeButtons()
{
    const qreal width = size().width(), margin = m_shape->margin;
    m_capsules.clear();
    const auto place = [&](const QList<Button *> &side, bool left) {
        QList<QRectF> capsules;
        const qreal wide = placeSide(side, capsules);
        // The icon of the program needs a little air before it, whatever the style.
        const qreal start = snapped(left ? std::max(margin, wide > 0 && side.first()->bare() ? 6.0 : 0.0) : width - margin - wide);
        for (QRectF &capsule : capsules) {
            m_capsules << capsule.translated(start, 0);
        }
        for (Button *button : side) {
            button->place.translate(start, 0);
        }
        return left ? start + wide : start;
    };
    m_titleFrom = place(m_left, true);
    m_titleTo = place(m_right, false);

    // Where a window ends with the screen, its buttons do as well: one can throw the pointer into the corner.
    const bool top = window()->isMaximizedVertically() || (window()->adjacentScreenEdges() & Qt::TopEdge);
    const auto seen = [](const QList<Button *> &side) {
        QList<Button *> all;
        std::copy_if(side.begin(), side.end(), std::back_inserter(all), [](Button *button) { return button->isVisible(); });
        return all;
    };
    const QList<Button *> left = seen(m_left), right = seen(m_right);
    for (Button *button : left + right) {
        QRectF area = button->place;
        if (!top) {
            area.setTop(Grip - 1);
        }
        if (window()->isMaximizedHorizontally()) {
            if (!left.isEmpty() && button == left.first()) {
                area.setLeft(0);
            }
            if (!right.isEmpty() && button == right.last()) {
                area.setRight(width);
            }
        }
        button->setGeometry(area);
    }
}

void Frame::arrange()
{
    const qreal width = size().width(), height = snapped(m_shape->height);
    const bool whole = window()->isMaximized();
    const bool top = window()->isMaximizedVertically() || (window()->adjacentScreenEdges() & Qt::TopEdge);
    const qreal side = whole ? 0 : Grip, above = top ? 0 : Grip - 1;
    setTitleBar(QRectF(side, above, width - 2 * side, height - above));
    placeButtons();
    update();
}

QPainterPath Frame::outline() const
{
    const BorderRadius r = corners();
    const QRectF all = QRectF(QPointF(), size());
    const bool shaded = window()->isShaded();
    QPainterPath path;
    const auto corner = [&path](QPointF at, qreal radius, QPointF inwards, qreal from) {
        if (radius > 0) {
            const QPointF middle = at + inwards * radius;
            path.arcTo(QRectF(middle.x() - radius, middle.y() - radius, 2 * radius, 2 * radius), from, -90);
        } else {
            path.lineTo(at);
        }
    };
    path.moveTo(all.left(), all.center().y());
    corner(all.topLeft(), r.topLeft(), {1, 1}, 180);
    corner(all.topRight(), r.topRight(), {-1, 1}, 90);
    corner(all.bottomRight(), shaded ? r.topRight() : r.bottomRight(), {-1, -1}, 0);
    corner(all.bottomLeft(), shaded ? r.topLeft() : r.bottomLeft(), {1, -1}, 270);
    path.closeSubpath();
    return path;
}

void Frame::paint(QPainter *painter, const QRectF &area)
{
    painter->save();
    painter->setRenderHint(QPainter::Antialiasing, !isOpaque());
    painter->fillPath(outline(), ground());
    painter->setRenderHint(QPainter::Antialiasing);

    const QRectF line(0, 0, size().width(), snapped(m_shape->height));
    if (area.intersects(line)) {
        painter->setPen(Qt::NoPen);
        for (const QRectF &capsule : std::as_const(m_capsules)) {
            painter->setBrush(mixed(ink(), ground(), 0.09));
            painter->drawRoundedRect(capsule, capsule.height() / 2, capsule.height() / 2);
        }

        QFont font = settings()->font();
        font.setWeight(QFont::Weight(std::max<int>(font.weight(), QFont::DemiBold)));
        const QFontMetricsF metrics(font, painter->device());
        constexpr qreal gap = 12;
        // Beside the icon of the program there is air already.
        QRectF room(m_titleFrom + (!m_left.isEmpty() && m_left.last()->bare() ? 2 : gap), line.top(), 0, line.height());
        room.setRight(m_titleTo - gap);
        if (room.width() > 0) {
            const QString title = metrics.elidedText(window()->caption(), Qt::ElideRight, room.width());
            const qreal wide = metrics.horizontalAdvance(title);
            qreal x = room.left();
            if (m_shape->centred) {
                x = std::clamp((line.width() - wide) / 2, room.left(), std::max(room.left(), room.right() - wide));
            }
            const qreal base = line.center().y() + (metrics.ascent() - metrics.descent()) / 2;
            painter->setFont(font);
            painter->setPen(ink());
            painter->drawText(QPointF(snapped(x), snapped(base)), title);
        }
        for (const Button *button : m_left + m_right) {
            const_cast<Button *>(button)->paint(painter, area);
        }
    }
    painter->restore();
}

#include "frame.moc"

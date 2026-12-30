#include "button.h"
#include "frame.h"

#include <KDecoration3/ScaleHelpers>

#include <QIcon>
#include <QPainter>
#include <QPainterPath>

using KDecoration3::DecoratedWindow;
using Type = KDecoration3::DecorationButtonType;

Button::Button(Type type, Frame *frame)
    : DecorationButton(type, frame, frame)
    , m_frame(frame)
{
    DecoratedWindow *w = frame->window();
    // What is drawn can be larger than what can be pressed.
    for (auto signal : {&DecorationButton::hoveredChanged, &DecorationButton::pressedChanged}) {
        connect(this, signal, frame, [this] { m_frame->update(place); });
    }
    const auto follow = [this](bool now, auto signal) {
        setVisible(now);
        connect(m_frame->window(), signal, this, &Button::setVisible);
    };
    switch (type) {
    case Type::Close: follow(w->isCloseable(), &DecoratedWindow::closeableChanged); break;
    case Type::Maximize: follow(w->isMaximizeable(), &DecoratedWindow::maximizeableChanged); break;
    case Type::Minimize: follow(w->isMinimizeable(), &DecoratedWindow::minimizeableChanged); break;
    case Type::ContextHelp: follow(w->providesContextHelp(), &DecoratedWindow::providesContextHelpChanged); break;
    case Type::Shade: follow(w->isShadeable(), &DecoratedWindow::shadeableChanged); break;
    case Type::ApplicationMenu: follow(w->hasApplicationMenu(), &DecoratedWindow::hasApplicationMenuChanged); break;
    case Type::Menu: connect(w, &DecoratedWindow::iconChanged, this, [this] { update(); }); break;
    default: break;
    }
}

bool Button::bare() const
{
    return type() == Type::Menu || type() == Type::Spacer;
}

qreal Button::width() const
{
    const Shape &shape = m_frame->shape();
    switch (type()) {
    case Type::Menu: return shape.icon + 16;
    case Type::Spacer: return 12;
    default: return shape.button;
    }
}

void Button::paint(QPainter *painter, const QRectF &area)
{
    if (!isVisible() || type() == Type::Spacer || !place.intersects(area)) {
        return;
    }
    const Shape &shape = m_frame->shape();
    painter->save();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setPen(Qt::NoPen);
    if (type() == Type::Menu) {
        const QSizeF size(shape.icon, shape.icon);
        QRectF at(place.center() - QPointF(size.width(), size.height()) / 2, size);
        at.moveTopLeft(KDecoration3::snapToPixelGrid(at.topLeft(), m_frame->scale()));
        painter->setOpacity(m_frame->active() ? 1 : 0.7);
        // paint() takes whole pixels only, so the picture is fetched as large as it is on the screen.
        painter->setRenderHint(QPainter::SmoothPixmapTransform);
        const QPixmap picture = m_frame->window()->icon().pixmap(size.toSize(), m_frame->scale());
        painter->drawPixmap(at, picture, QRectF(QPointF(), QSizeF(picture.size())));
        painter->restore();
        return;
    }

    QRectF face = place;
    if (shape.face > 0) {
        face = QRectF(place.center() - QPointF(shape.face, shape.face) / 2, QSizeF(shape.face, shape.face));
    }
    QColor colour = m_frame->ink(), under = Qt::transparent;
    if (shape.capsule && first && m_frame->active()) {
        under = m_frame->accent();
    }
    if (isHovered() || isPressed()) {
        const bool closes = type() == Type::Close;
        const QColor over = closes ? m_frame->red() : m_frame->ink();
        const QColor base = under.alpha() ? under : m_frame->ground();
        under = closes ? mixed(over, m_frame->ground(), isPressed() ? 0.8 : 1) : mixed(over, base, isPressed() ? 0.22 : 0.13);
    } else if (isChecked() && type() != Type::Maximize) {
        under = mixed(m_frame->ink(), m_frame->ground(), 0.13);
    }
    if (under.alpha()) {
        QPainterPath path;
        if (shape.face > 0) {
            path.addEllipse(face);
        } else {
            path.addRect(face);
            path = path.intersected(m_frame->outline());
        }
        painter->fillPath(path, under);
        colour = readableOn(under);
    }
    if (!isEnabled()) {
        colour.setAlphaF(0.4);
    }
    drawGlyph(painter, colour);
    painter->restore();
}

// The drawings stand on a field of 24 by 24, like the icons of Hale.
void Button::drawGlyph(QPainter *painter, const QColor &colour) const
{
    QPainterPath path;
    const auto line = [&path](std::initializer_list<QPointF> points) {
        path.moveTo(*points.begin());
        for (auto point = points.begin() + 1; point != points.end(); ++point) {
            path.lineTo(*point);
        }
    };
    const qreal up = isChecked() ? -1 : 1; // what is pressed already shows the way back
    const auto arrow = [&](qreal way, qreal tip) {
        line({{7, 12 - way * (tip - 5)}, {12, 12 - way * tip}, {17, 12 - way * (tip - 5)}});
    };
    switch (type()) {
    case Type::Close:
        line({{6, 6}, {18, 18}});
        line({{18, 6}, {6, 18}});
        break;
    case Type::Minimize:
        line({{5, 12}, {19, 12}});
        break;
    case Type::Maximize:
        if (isChecked()) {
            path.addRoundedRect(QRectF(5, 8.5, 10.5, 10.5), 2, 2);
            path.moveTo(9, 5);
            path.lineTo(17, 5);
            path.quadTo(19, 5, 19, 7);
            path.lineTo(19, 15);
        } else {
            path.addRoundedRect(QRectF(5.5, 5.5, 13, 13), 2, 2);
        }
        break;
    case Type::KeepAbove:
        line({{6, 5}, {18, 5}});
        line({{12, 20}, {12, 9}});
        arrow(1, 3);
        break;
    case Type::KeepBelow:
        line({{6, 19}, {18, 19}});
        line({{12, 4}, {12, 15}});
        arrow(-1, 3);
        break;
    case Type::Shade:
        line({{6, 6}, {18, 6}});
        arrow(up, 0.5 + 2 * up);
        break;
    case Type::OnAllDesktops:
        path.addEllipse(QPointF(12, 12), 7, 7);
        if (isChecked()) {
            path.addEllipse(QPointF(12, 12), 2, 2);
        }
        break;
    case Type::ApplicationMenu:
        line({{5, 7}, {19, 7}});
        line({{5, 12}, {19, 12}});
        line({{5, 17}, {19, 17}});
        break;
    case Type::ContextHelp:
        path.moveTo(8.5, 9);
        path.cubicTo(8.5, 4, 15.5, 4, 15.5, 9);
        path.cubicTo(15.5, 11.5, 12, 11.5, 12, 14.5);
        line({{12, 18.6}, {12, 18.7}});
        break;
    case Type::ExcludeFromCapture:
        path.addEllipse(QPointF(12, 12), 8, 5.5);
        line({{5, 19}, {19, 5}});
        break;
    default:
        return;
    }

    const Shape &shape = m_frame->shape();
    const qreal scale = m_frame->scale(), size = KDecoration3::snapToPixelGrid(shape.glyph, scale);
    // The straight lines lie in the middle of a pixel, or on the edge between two when they are two wide: then they are sharp.
    const qreal width = std::max(1.0, std::round(shape.line * scale)) / scale;
    const bool odd = int(std::lround(width * scale)) % 2;
    QPointF middle = KDecoration3::snapToPixelGrid(place.center(), scale);
    if (odd) {
        middle += QPointF(0.5, 0.5) / scale;
    }
    const auto sharp = [&](const QPainterPath &from) {
        QPainterPath to = from;
        for (int i = 0; i < to.elementCount(); ++i) {
            const QPointF at = QPointF(to.elementAt(i).x - 12, to.elementAt(i).y - 12) * size / 24;
            to.setElementPositionAt(i, middle.x() + KDecoration3::snapToPixelGrid(at.x(), scale), middle.y() + KDecoration3::snapToPixelGrid(at.y(), scale));
        }
        return to;
    };
    // Slanting lines look thinner than straight ones.
    const qreal pen = type() == Type::Close ? width * 1.25 : width;
    const bool round = type() == Type::ContextHelp || type() == Type::ExcludeFromCapture || type() == Type::OnAllDesktops;
    painter->setBrush(Qt::NoBrush);
    painter->setPen(QPen(colour, pen, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
    painter->drawPath(round ? QTransform().translate(middle.x(), middle.y()).scale(size / 24, size / 24).translate(-12, -12).map(path) : sharp(path));
}

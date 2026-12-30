// The frame of a window: one piece with the window, round at all four corners.
#pragma once

#include "shape.h"

#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/Decoration>

#include <QColor>
#include <QList>
#include <QVariant>

class Button;

class Frame : public KDecoration3::Decoration
{
    Q_OBJECT

public:
    explicit Frame(QObject *parent = nullptr, const QVariantList &args = {});

    bool init() override;
    void paint(QPainter *painter, const QRectF &area) override;

    const Shape &shape() const
    {
        return *m_shape;
    }
    qreal scale() const;
    bool active() const;
    QColor ground() const;
    QColor ink() const; // of the title and the buttons, quieter while another window has the keyboard
    QColor accent() const;
    QColor onAccent() const;
    QColor red() const;
    QPainterPath outline() const; // of the whole window, with its round corners

private:
    void read();
    void makeButtons();
    void arrange();
    void placeButtons();
    void dress();
    qreal placeSide(const QList<Button *> &side, QList<QRectF> &capsules);
    KDecoration3::BorderRadius corners() const;
    qreal snapped(qreal value) const;

    const Shape *m_shape = &Shape::named(QString());
    qreal m_radius = 0;
    QList<Button *> m_left, m_right;
    QList<QRectF> m_capsules;
    qreal m_titleFrom = 0, m_titleTo = 0;
};

QColor mixed(const QColor &over, const QColor &under, qreal share);
QColor readableOn(const QColor &ground);

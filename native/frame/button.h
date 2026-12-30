#pragma once

#include <KDecoration3/DecorationButton>

class Frame;

class Button : public KDecoration3::DecorationButton
{
    Q_OBJECT

public:
    Button(KDecoration3::DecorationButtonType type, Frame *frame);

    void paint(QPainter *painter, const QRectF &area) override;

    // The place it is drawn at. Its geometry, where it can be pressed, may be larger.
    QRectF place;
    bool first = false; // in its capsule
    qreal width() const;
    bool bare() const; // the icon of the program and gaps, which are no part of a capsule

private:
    void drawGlyph(QPainter *painter, const QColor &colour) const;
    Frame *const m_frame;
};

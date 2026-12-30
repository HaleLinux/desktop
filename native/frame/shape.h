// The three frames of Hale, in pixels at scale 1. They come from the drawings of the desktops Tan, Ada and Pano.
#pragma once

#include <QString>

struct Shape {
    qreal height; // of the title line
    qreal radius; // of the corners, unless kwinrc says something else
    qreal margin; // left and right of what stands in the title line
    qreal button; // width of a button
    qreal face; // of the round ground under a button; 0: the ground fills the whole button
    qreal glyph; // size of the drawing on a button
    qreal line; // its thickness
    qreal icon; // size of the icon of the program
    bool capsule; // the buttons lie together on a ground of their own, and the first one has the colour of the accent
    bool centred; // the title stands in the middle

    static const Shape &named(const QString &name)
    {
        static const Shape tan{46, 22, 8, 36, 34, 17, 1.4, 20, false, false};
        static const Shape ada{42, 24, 14, 26, 22, 12, 1.3, 18, true, true};
        static const Shape pano{40, 11, 0, 46, 0, 15, 1.2, 18, false, false};
        return name == QLatin1String("ada") ? ada : name == QLatin1String("pano") ? pano : tan;
    }
};

#pragma once

#include <KDecoration3/DecorationShadow>

#include <QColor>
#include <memory>

// The soft shadow of a window with corners of this radius. Windows that look alike share one.
std::shared_ptr<KDecoration3::DecorationShadow> shadowFor(qreal radius, const QColor &colour);

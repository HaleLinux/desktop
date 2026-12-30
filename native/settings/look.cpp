#include "look.h"

#include <KConfig>
#include <KConfigGroup>
#include <KUser>

#include <QFileInfo>
#include <QLocale>
#include <QStandardPaths>

namespace
{
QString file()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/halerc");
}
}

Look::Look(QObject *parent)
    : QObject(parent)
{
    // The file is replaced as a whole when the desktop changes, and may not be there yet: so the folder is watched as well.
    m_watcher.addPath(QFileInfo(file()).path());
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, &Look::read);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, &Look::read);
    read();
}

void Look::read()
{
    if (!m_watcher.files().contains(file()) && QFileInfo::exists(file())) {
        m_watcher.addPath(file());
    }
    const KConfig config(QStringLiteral("halerc"), KConfig::NoGlobals);
    QString style = config.group(QStringLiteral("Look")).readEntry("Style", QString());
    if (style != QLatin1String("ada") && style != QLatin1String("pano")) {
        style = QStringLiteral("tan");
    }
    if (style != m_style) {
        m_style = style;
        Q_EMIT styleChanged();
    }
}

bool Look::turkish() const
{
    return QLocale().language() == QLocale::Turkish;
}

QString Look::person() const
{
    const KUser user;
    const QString name = user.property(KUser::FullName).toString();
    return name.isEmpty() ? user.loginName() : name;
}

QUrl Look::picture() const
{
    const QString path = KUser().faceIconPath();
    return path.isEmpty() ? QUrl() : QUrl::fromLocalFile(path);
}

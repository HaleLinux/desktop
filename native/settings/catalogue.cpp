#include "catalogue.h"

#include <KAuthorized>
#include <KCModuleData>
#include <KPluginFactory>

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QLocale>
#include <QTimer>

#include <algorithm>

namespace
{
QString said(const QJsonObject &entry, const char *what)
{
    static const bool turkish = QLocale().language() == QLocale::Turkish;
    return entry.value(QLatin1String(what) + QLatin1String(turkish ? "tr" : "en")).toString();
}

// Small letters without their marks, so that "guc" finds "Güç" and "isik" finds "Işık".
QString plain(const QString &text)
{
    QString all;
    const QString apart = QLocale(QLocale::Turkish).toLower(text).normalized(QString::NormalizationForm_D);
    for (const QChar c : apart) {
        if (c.category() != QChar::Mark_NonSpacing) {
            all += c == QChar(0x131) ? QLatin1Char('i') : c;
        }
    }
    return all;
}
}

Catalogue::Catalogue(QObject *parent)
    : QObject(parent)
{
    QFile file(QStringLiteral(":/data/table.json"));
    if (file.open(QIODevice::ReadOnly)) {
        m_table = QJsonDocument::fromJson(file.readAll()).object();
    }
    QList<KPluginMetaData> all = KPluginMetaData::findPlugins(QStringLiteral("plasma/kcms/systemsettings"));
    all += KPluginMetaData::findPlugins(QStringLiteral("plasma/kcms/systemsettings_qwidgets"));
    all << KPluginMetaData(QStringLiteral("plasma/kcms/kcm_about-distro"));
    const QJsonArray never = m_table.value(QLatin1String("never")).toArray();
    for (const KPluginMetaData &data : std::as_const(all)) {
        const QStringList made = data.formFactors(), platforms = data.value(QStringLiteral("X-KDE-OnlyShowOnQtPlatforms"), QStringList());
        if (data.isValid() && (made.isEmpty() || made.contains(QLatin1String("desktop"))) && (platforms.isEmpty() || platforms.contains(QLatin1String("wayland")))
            && !never.contains(data.pluginId()) && KAuthorized::authorizeControlModule(data.pluginId())) {
            m_found.insert(data.pluginId(), data);
        }
    }
    arrange();
    // For that the pages themselves have to be loaded, so the window comes first.
    QTimer::singleShot(1500, this, &Catalogue::askForRelevance);
}

QVariantMap Catalogue::described(const QJsonObject &entry, const QString &area) const
{
    const QString id = entry.value(QLatin1String("id")).toString();
    const KPluginMetaData data = m_found.value(id);
    QString also = data.name() + QLatin1Char(' ') + data.description() + QLatin1Char(' ') + data.value(QStringLiteral("X-KDE-Keywords"));
    also += QLatin1Char(' ') + entry.value(QLatin1String("words")).toString() + QLatin1Char(' ') + entry.value(QLatin1String("tr")).toString()
        + QLatin1Char(' ') + entry.value(QLatin1String("en")).toString();
    const QString name = said(entry, ""), line = said(entry, "a");
    return {
        {QStringLiteral("id"), id},
        {QStringLiteral("area"), area},
        {QStringLiteral("name"), name.isEmpty() ? data.name() : name},
        {QStringLiteral("line"), name.isEmpty() ? data.description() : line},
        {QStringLiteral("glyph"), entry.value(QLatin1String("glyph")).toString(QStringLiteral("sliders"))},
        {QStringLiteral("colour"), entry.value(QLatin1String("colour")).toString(QStringLiteral("grey"))},
        {QStringLiteral("main"), entry.value(QLatin1String("main")).toBool()},
        {QStringLiteral("words"), plain(also)},
    };
}

void Catalogue::arrange()
{
    m_areas.clear();
    QStringList left = m_found.keys();
    const QJsonArray areas = m_table.value(QLatin1String("areas")).toArray();
    for (const QJsonValue &value : areas) {
        const QJsonObject area = value.toObject();
        const QString id = area.value(QLatin1String("id")).toString();
        QVariantList pages;
        const QJsonArray entries = area.value(QLatin1String("pages")).toArray();
        for (const QJsonValue &entry : entries) {
            const QString page = entry.toObject().value(QLatin1String("id")).toString();
            if ((left.removeAll(page) && !m_useless.contains(page)) || page.startsWith(QLatin1String("center:"))) {
                pages << described(entry.toObject(), id);
            }
        }
        if (!pages.isEmpty()) {
            QVariantMap all = described(area, id);
            all.insert(QStringLiteral("pages"), pages);
            m_areas << all;
        }
    }
    const QJsonObject rest = m_table.value(QLatin1String("rest")).toObject();
    QVariantList pages;
    for (const QString &id : std::as_const(left)) {
        if (m_useless.contains(id)) {
            continue;
        }
        pages << described({{QStringLiteral("id"), id}}, QStringLiteral("rest"));
    }
    std::sort(pages.begin(), pages.end(), [](const QVariant &a, const QVariant &b) {
        return QString::localeAwareCompare(a.toMap().value(QStringLiteral("name")).toString(), b.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    QVariantMap last = described(rest, QStringLiteral("rest"));
    last.insert(QStringLiteral("pages"), pages);
    m_areas << last;
    Q_EMIT changed();
}

// A computer without a touchpad has no page for it. Only these pages know.
void Catalogue::askForRelevance()
{
    const auto all = m_found.values();
    for (const KPluginMetaData &data : all) {
        if (!data.value(QStringLiteral("X-KDE-System-Settings-Uses-ModuleData"), false)) {
            continue;
        }
        KCModuleData *module = KPluginFactory::instantiatePlugin<KCModuleData>(data, this).plugin;
        if (!module) {
            continue;
        }
        const auto look = [this, module, data] {
            const QString id = data.pluginId();
            if (module->isRelevant() == !m_useless.contains(id)) {
                return;
            }
            if (!m_useless.remove(id)) {
                m_useless.insert(id);
            }
            arrange();
        };
        connect(module, &KCModuleData::loaded, this, look);
        connect(module, &KCModuleData::relevantChanged, this, look);
    }
}

QVariantList Catalogue::often() const
{
    QVariantList all;
    const QJsonArray often = m_table.value(QLatin1String("often")).toArray();
    for (const QJsonValue &id : often) {
        const QVariantMap one = page(id.toString());
        if (!one.isEmpty()) {
            all << one;
        }
    }
    return all;
}

QVariantMap Catalogue::page(const QString &id) const
{
    for (const QVariant &area : m_areas) {
        const QVariantList pages = area.toMap().value(QStringLiteral("pages")).toList();
        for (const QVariant &page : pages) {
            if (page.toMap().value(QStringLiteral("id")).toString() == id) {
                return page.toMap();
            }
        }
    }
    if (!m_useless.contains(id)) {
        return {};
    }
    const QJsonArray areas = m_table.value(QLatin1String("areas")).toArray();
    for (const QJsonValue &area : areas) {
        const QJsonArray pages = area.toObject().value(QLatin1String("pages")).toArray();
        for (const QJsonValue &page : pages) {
            if (page.toObject().value(QLatin1String("id")).toString() == id) {
                return described(page.toObject(), area.toObject().value(QLatin1String("id")).toString());
            }
        }
    }
    return described({{QStringLiteral("id"), id}}, QStringLiteral("rest"));
}

QVariantMap Catalogue::area(const QString &id) const
{
    for (const QVariant &area : m_areas) {
        if (area.toMap().value(QStringLiteral("id")).toString() == id) {
            return area.toMap();
        }
    }
    return {};
}

QString Catalogue::instead(const QString &id) const
{
    return m_table.value(QLatin1String("instead")).toObject().value(id).toString();
}

QVariantList Catalogue::find(const QString &words) const
{
    const QStringList wanted = plain(words).split(QLatin1Char(' '), Qt::SkipEmptyParts);
    QList<std::pair<int, QVariant>> found;
    for (const QVariant &area : m_areas) {
        const QVariantMap place = area.toMap();
        const QVariantList pages = place.value(QStringLiteral("pages")).toList();
        for (const QVariant &value : pages) {
            QVariantMap page = value.toMap();
            const QString name = plain(page.value(QStringLiteral("name")).toString());
            const QString all = QLatin1Char(' ') + page.value(QStringLiteral("words")).toString() + QLatin1Char(' ') + plain(page.value(QStringLiteral("line")).toString());
            int marks = 0;
            for (const QString &word : wanted) {
                const QString begins = QLatin1Char(' ') + word;
                const int one = name.startsWith(word) ? 8 : name.contains(begins) ? 6 : all.contains(begins) ? 3 : all.contains(word) ? 1 : 0;
                if (!one) {
                    marks = 0;
                    break;
                }
                marks += one;
            }
            if (marks) {
                page.insert(QStringLiteral("where"), place.value(QStringLiteral("name")));
                found << std::pair(place.value(QStringLiteral("id")) == QLatin1String("rest") ? marks - 1 : marks, QVariant(page));
            }
        }
    }
    std::stable_sort(found.begin(), found.end(), [](const auto &a, const auto &b) { return a.first > b.first; });
    QVariantList pages;
    for (const auto &one : std::as_const(found)) {
        pages << one.second;
    }
    return pages;
}

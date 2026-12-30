// What there is to set: KDE's pages, found by their descriptions alone, under the names and in the areas of data/table.json.
// A page that the table does not know lands in the last area, so nothing is ever missing.
#pragma once

#include <KPluginMetaData>

#include <QHash>
#include <QJsonObject>
#include <QObject>
#include <QSet>
#include <QVariantMap>

class Catalogue : public QObject
{
    Q_OBJECT
    // [{id, name, line, glyph, colour, pages: [{id, name, line, glyph, colour, main, area}]}], the last one has the id "rest"
    Q_PROPERTY(QVariantList areas READ areas NOTIFY changed)
    Q_PROPERTY(QVariantList often READ often NOTIFY changed)

public:
    explicit Catalogue(QObject *parent = nullptr);

    QVariantList areas() const
    {
        return m_areas;
    }
    QVariantList often() const;
    Q_INVOKABLE QVariantMap page(const QString &id) const; // empty if there is none
    Q_INVOKABLE QVariantMap area(const QString &id) const;
    Q_INVOKABLE QVariantList find(const QString &words) const; // the best first
    // Where a page that would take Hale's desktop apart leads instead, such as "center:look". Empty for all others.
    Q_INVOKABLE QString instead(const QString &id) const;

    KPluginMetaData metaData(const QString &id) const
    {
        return m_found.value(id);
    }

Q_SIGNALS:
    void changed();

private:
    void arrange();
    void askForRelevance();
    QVariantMap described(const QJsonObject &entry, const QString &area) const;

    QJsonObject m_table;
    QHash<QString, KPluginMetaData> m_found;
    QSet<QString> m_useless; // on this computer, such as the page of a touchpad that is not there; opened only by name
    QVariantList m_areas;
};

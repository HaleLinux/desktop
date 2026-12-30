// Holds the page of KDE that is open. It is a widget with a scene of its own, whatever it is made of, and lies over the place
// that qml/Stage.qml keeps free: some pages cover their whole scene, and that must not be the window. Saving, authorisation and
// unsaved changes go as in KDE's own System Settings.
#pragma once

#include <KAbstractConfigModule>

#include <QObject>
#include <QPointer>
#include <QRectF>
#include <memory>

class Catalogue;
class KPluginMetaData;
class QQmlEngine;
class QWidget;

class Host : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString page READ page NOTIFY pageChanged) // empty while none is open
    Q_PROPERTY(KAbstractConfigModule *module READ module NOTIFY pageChanged)
    Q_PROPERTY(bool needsApply READ needsApply NOTIFY buttonsChanged)
    Q_PROPERTY(bool hasDefaults READ hasDefaults NOTIFY buttonsChanged)

public:
    Host(const Catalogue &catalogue, std::shared_ptr<QQmlEngine> engine, QWidget *window);
    ~Host() override;

    QString page() const
    {
        return m_page;
    }
    KAbstractConfigModule *module() const
    {
        return m_module;
    }
    bool needsApply() const;
    bool hasDefaults() const;

    Q_INVOKABLE bool focusPage(); // the keyboard to the page; false if none is open
    void setArguments(const QStringList &arguments); // for the next page
    Q_INVOKABLE void open(const QString &id);
    Q_INVOKABLE void close();
    Q_INVOKABLE bool apply();
    Q_INVOKABLE void reset();
    Q_INVOKABLE void defaults();
    // Asks about changes that are not saved yet. False: the person wants to stay.
    Q_INVOKABLE bool mayLeave();
    Q_INVOKABLE void place(const QRectF &area); // where the page goes; an empty one hides it
    // Opens a page of Hale Center, for ids such as "center:look".
    Q_INVOKABLE void launch(const QString &id);

Q_SIGNALS:
    void pageChanged();
    void buttonsChanged();
    void wantsAway(bool back); // Alt with an arrow, pressed in the page

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    QWidget *sheetFor(const KPluginMetaData &data, const QVariantList &arguments);
    void quieten(QWidget *page);

    const Catalogue &m_catalogue;
    const std::shared_ptr<QQmlEngine> m_engine;
    QWidget *const m_window;
    QPointer<QWidget> m_sheet;
    QPointer<QObject> m_quiet; // qml/Quiet.qml, for a page made with QML
    QPointer<KAbstractConfigModule> m_module;
    QString m_page;
    QVariantList m_arguments;
    QRectF m_place;
    bool m_asking = false;
    bool m_touched = false; // by the person, since the page is open
    bool m_restless = false; // the page speaks of changes that nobody made
};

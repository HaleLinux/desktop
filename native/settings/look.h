// How the window looks: the style of the desktop, and the person it belongs to.
#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QUrl>

class Look : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString style READ style NOTIFY styleChanged) // tan, ada or pano
    Q_PROPERTY(bool turkish READ turkish CONSTANT)
    Q_PROPERTY(QString person READ person CONSTANT)
    Q_PROPERTY(QUrl picture READ picture CONSTANT) // empty without one

public:
    explicit Look(QObject *parent = nullptr);

    QString style() const
    {
        return m_style;
    }
    bool turkish() const;
    QString person() const;
    QUrl picture() const;

Q_SIGNALS:
    void styleChanged();

private:
    void read();

    QFileSystemWatcher m_watcher;
    QString m_style;
};

#pragma once

#include <QWidget>

class Catalogue;
class Host;
class Look;
class QQuickWidget;

class Window : public QWidget
{
    Q_OBJECT

public:
    Window();
    // WHERE is the id of a page, "search:" with words, or nothing. False if another program has taken care of it.
    bool go(const QString &where, const QStringList &arguments);

protected:
    void closeEvent(QCloseEvent *event) override;
    void resizeEvent(QResizeEvent *event) override;

private:
    Catalogue *const m_catalogue;
    Look *const m_look;
    QQuickWidget *m_view;
    Host *m_host;
};

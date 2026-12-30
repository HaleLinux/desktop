#include "window.h"
#include "catalogue.h"
#include "host.h"
#include "look.h"

#include <KConfigGroup>
#include <KSharedConfig>

#include <QCloseEvent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWidget>
#include <QScreen>
#include <QShortcut>

Window::Window()
    : m_catalogue(new Catalogue(this))
    , m_look(new Look(this))
{
    // The pages are made in the same engine: they look and speak like the window around them.
    const auto engine = std::make_shared<QQmlEngine>();
    m_view = new QQuickWidget(engine.get(), this);
    m_host = new Host(*m_catalogue, engine, this);
    qmlRegisterSingletonInstance("org.halelinux.settings.native", 1, 0, "Catalogue", m_catalogue);
    qmlRegisterSingletonInstance("org.halelinux.settings.native", 1, 0, "Look", m_look);
    qmlRegisterSingletonInstance("org.halelinux.settings.native", 1, 0, "Host", m_host);
    qmlRegisterUncreatableType<KAbstractConfigModule>("org.halelinux.settings.native", 1, 0, "Module", QString());
    m_view->setResizeMode(QQuickWidget::SizeRootObjectToView);
    m_view->setSource(QUrl(QStringLiteral("qrc:/qml/Main.qml")));
    m_view->setFocus();
    setFocusProxy(m_view);

    // Here and not in QML: they also have to work while the page has the keyboard.
    const auto key = [this](const QKeySequence &keys, const char *what) {
        const auto shortcut = new QShortcut(keys, this);
        const auto act = [this, what] {
            m_view->setFocus(Qt::ShortcutFocusReason);
            QMetaObject::invokeMethod(m_view->rootObject(), what);
        };
        connect(shortcut, &QShortcut::activated, this, act);
        connect(shortcut, &QShortcut::activatedAmbiguously, this, act); // some pages have a search of their own
    };
    connect(m_host, &Host::wantsAway, this, [this](bool back) {
        QMetaObject::invokeMethod(m_view->rootObject(), back ? "back" : "forward");
    });
    key(QKeySequence(Qt::ALT | Qt::Key_Left), "back");
    key(QKeySequence(Qt::ALT | Qt::Key_Right), "forward");
    key(QKeySequence(Qt::CTRL | Qt::Key_F), "search");
    connect(new QShortcut(QKeySequence::Quit, this), &QShortcut::activated, this, &QWidget::close);
    // Between the window and the page.
    connect(new QShortcut(QKeySequence(Qt::Key_F6), this), &QShortcut::activated, this, [this] {
        if (!m_view->hasFocus() || !m_host->focusPage()) {
            m_view->setFocus(Qt::ShortcutFocusReason);
        }
    });

    const KConfigGroup state(KSharedConfig::openStateConfig(), QStringLiteral("Window"));
    setMinimumSize(720, 480);
    // With room for the title and the bars of the desktop, also on a small screen.
    resize(state.readEntry("Size", QSize(1080, 740)).boundedTo(screen()->size() - QSize(60, 150)));
}

bool Window::go(const QString &where, const QStringList &arguments)
{
    QString to = where;
    if (const QString other = m_catalogue->instead(where); !other.isEmpty()) {
        to = other;
    }
    if (to.startsWith(QLatin1String("center:"))) {
        m_host->launch(to);
        return false;
    }
    m_host->setArguments(arguments);
    QMetaObject::invokeMethod(m_view->rootObject(), "show", Q_ARG(QVariant, to));
    return true;
}

void Window::closeEvent(QCloseEvent *event)
{
    if (!m_host->mayLeave()) {
        event->ignore();
        return;
    }
    KConfigGroup state(KSharedConfig::openStateConfig(), QStringLiteral("Window"));
    if (!isMaximized()) {
        state.writeEntry("Size", size());
    }
    state.config()->syncNow();
    QWidget::closeEvent(event);
}

void Window::resizeEvent(QResizeEvent *event)
{
    m_view->resize(event->size());
}

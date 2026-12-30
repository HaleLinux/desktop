#include "host.h"
#include "catalogue.h"

#include <KAuth/Action>
#include <KAuth/ExecuteJob>
#include <KCModule>
#include <KCModuleLoader>
#include <KWaylandExtras>

#include <QApplication>
#include <QKeyEvent>
#include <QLocale>
#include <QMessageBox>
#include <QProcess>
#include <QPushButton>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWidget>
#include <QScopedValueRollback>
#include <QScrollArea>
#include <QTimer>
#include <QVBoxLayout>
#include <QWindow>

namespace
{
QString say(const QString &turkish, const QString &english)
{
    return QLocale().language() == QLocale::Turkish ? turkish : english;
}
}

Host::Host(const Catalogue &catalogue, std::shared_ptr<QQmlEngine> engine, QWidget *window)
    : QObject(window)
    , m_catalogue(catalogue)
    , m_engine(std::move(engine))
    , m_window(window)
{
}

Host::~Host()
{
    delete m_module;
}

bool Host::needsApply() const
{
    return m_module && (m_module->buttons() & KAbstractConfigModule::Apply);
}

bool Host::hasDefaults() const
{
    return m_module && (m_module->buttons() & KAbstractConfigModule::Default);
}

void Host::setArguments(const QStringList &arguments)
{
    m_arguments = QVariantList(arguments.begin(), arguments.end());
}

void Host::open(const QString &id)
{
    const QVariantList arguments = std::exchange(m_arguments, {});
    if (id == m_page) {
        if (m_module && !arguments.isEmpty()) {
            Q_EMIT m_module->activationRequested(arguments);
        }
        return;
    }
    close();
    const KPluginMetaData data = m_catalogue.metaData(id);
    if (!data.isValid()) {
        return;
    }
    m_page = id;
    m_touched = m_restless = false;
    m_sheet = sheetFor(data, arguments);
    connect(m_module, &KAbstractConfigModule::buttonsChanged, this, &Host::buttonsChanged);
    m_module->load();
    qApp->installEventFilter(this);
    QTimer::singleShot(1500, m_module, [this] {
        m_restless = !m_touched && m_module && m_module->needsSave();
    });
    Q_EMIT pageChanged();
    Q_EMIT buttonsChanged();
    place(m_place);
}

QWidget *Host::sheetFor(const KPluginMetaData &data, const QVariantList &arguments)
{
    auto leaf = new QWidget(m_window); // the loader lays the page out in it
    KCModule *module = KCModuleLoader::loadModule(data, leaf, arguments, m_engine);
    m_module = module;
    if (!leaf->layout()) {
        auto layout = new QVBoxLayout(leaf);
        layout->setContentsMargins({});
        layout->addWidget(module->widget());
    }
    if (!data.fileName().contains(QLatin1String("systemsettings_qwidgets"))) {
        quieten(leaf);
        return leaf;
    }
    // These do not scroll by themselves.
    auto sheet = new QScrollArea(m_window);
    sheet->setFrameShape(QFrame::NoFrame);
    sheet->setWidgetResizable(true);
    sheet->setWidget(leaf);
    leaf->layout()->setContentsMargins(12, 0, 12, 8);
    return sheet;
}

// Takes the title off the page: the window already says it, in Hale's words.
void Host::quieten(QWidget *page)
{
    const auto view = page->findChild<QQuickWidget *>();
    if (!view || !view->rootObject()) {
        qWarning("the page %s did not open", qPrintable(m_page));
        return;
    }
    QQmlComponent component(m_engine.get(), QUrl(QStringLiteral("qrc:/qml/Quiet.qml")));
    QObject *quiet = component.createWithInitialProperties({{QStringLiteral("app"), QVariant::fromValue(view->rootObject())}});
    m_quiet = quiet;
    if (quiet) {
        quiet->setParent(view);
    } else {
        qWarning("%s", qPrintable(component.errorString()));
    }
}

void Host::close()
{
    if (m_page.isEmpty()) {
        return;
    }
    qApp->removeEventFilter(this);
    KAbstractConfigModule *old = m_module;
    QWidget *sheet = m_sheet;
    m_page.clear();
    m_module = nullptr;
    m_sheet = nullptr;
    Q_EMIT pageChanged();
    Q_EMIT buttonsChanged();
    sheet->hide();
    if (sheet->isAncestorOf(qApp->focusWidget())) {
        m_window->setFocus();
    }
    old->deleteLater();
    sheet->deleteLater();
}

bool Host::eventFilter(QObject *watched, QEvent *event)
{
    const auto type = event->type();
    const bool key = type == QEvent::KeyPress || type == QEvent::ShortcutOverride;
    if (!key && type != QEvent::MouseButtonPress && type != QEvent::TouchBegin && type != QEvent::TabletPress) {
        return false;
    }
    const auto widget = qobject_cast<QWidget *>(watched);
    if (!widget || !m_sheet || (widget != m_sheet && !m_sheet->isAncestorOf(widget))) {
        return false;
    }
    // A page made with QML has the same shortcut for its own subpages, and of two equal ones Qt takes neither.
    if (const auto pressed = key ? static_cast<QKeyEvent *>(event) : nullptr; pressed && (pressed->modifiers() & ~Qt::KeypadModifier) == Qt::AltModifier) {
        const bool back = pressed->key() == Qt::Key_Left;
        if ((back || pressed->key() == Qt::Key_Right) && !(back && m_quiet && m_quiet->property("deep").toBool())) {
            event->accept();
            if (type == QEvent::KeyPress) {
                QTimer::singleShot(0, this, [this, back] {
                    Q_EMIT wantsAway(back);
                });
            }
            return true;
        }
        return false;
    }
    m_touched = true;
    return false;
}

bool Host::apply()
{
    if (!m_module) {
        return true;
    }
    const QString name = m_module->authActionName();
    if (!name.isEmpty()) {
        KAuth::Action action(name);
        if (action.isValid() && action.status() != KAuth::Action::AuthorizedStatus) {
            action.setParentWindow(m_window->windowHandle());
            // The person may take a while, and may close the page in the meantime.
            const QPointer<KAbstractConfigModule> page = m_module;
            if (!action.execute(KAuth::Action::AuthorizeOnlyMode)->exec() || !page) {
                return false;
            }
        }
    }
    m_module->save();
    return true;
}

void Host::reset()
{
    if (m_module) {
        m_module->load();
    }
}

void Host::defaults()
{
    if (m_module) {
        m_module->defaults();
    }
}

bool Host::mayLeave()
{
    if (m_asking) {
        return false;
    }
    if (!m_module || !m_module->needsSave() || (m_restless && !m_touched)) {
        return true;
    }
    const QScopedValueRollback asking(m_asking, true);
    QMessageBox box(m_window);
    box.setIcon(QMessageBox::Question);
    box.setWindowTitle(say(QStringLiteral("Kaydedilmedi"), QStringLiteral("Not saved")));
    box.setText(say(QStringLiteral("Bu sayfada yaptığın değişiklikler uygulanmadı."), QStringLiteral("The changes on this page are not applied yet.")));
    const QPushButton *yes = box.addButton(say(QStringLiteral("Uygula"), QStringLiteral("Apply")), QMessageBox::AcceptRole);
    const QPushButton *no = box.addButton(say(QStringLiteral("Değişiklikleri bırak"), QStringLiteral("Leave them out")), QMessageBox::DestructiveRole);
    QPushButton *stay = box.addButton(say(QStringLiteral("Sayfada kal"), QStringLiteral("Stay on the page")), QMessageBox::RejectRole);
    box.setEscapeButton(stay);
    box.exec();
    if (box.clickedButton() == yes) {
        return apply();
    }
    if (box.clickedButton() != no) {
        return false;
    }
    reset(); // some pages show at once what they would set
    return true;
}

void Host::place(const QRectF &area)
{
    m_place = area;
    if (m_sheet) {
        m_sheet->setGeometry(area.toAlignedRect());
        m_sheet->setVisible(!area.isEmpty());
        m_sheet->raise();
    }
}

bool Host::focusPage()
{
    if (!m_sheet || !m_sheet->isVisible()) {
        return false;
    }
    // The first thing in it that takes the keyboard. A page made with QML is one widget.
    const auto all = m_sheet->findChildren<QWidget *>();
    for (QWidget *widget : all) {
        if (widget->isVisible() && widget->isEnabled() && (widget->focusPolicy() & Qt::TabFocus) && !qobject_cast<QScrollArea *>(widget)) {
            widget->setFocus(Qt::OtherFocusReason);
            return true;
        }
    }
    return false;
}

void Host::launch(const QString &id)
{
    const QString page = id.section(QLatin1Char(':'), 1);
    const auto start = [page](const QString &token) {
        QProcess program;
        program.setProgram(QStringLiteral("hale-center"));
        program.setArguments({page});
        QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
        environment.insert(QStringLiteral("XDG_ACTIVATION_TOKEN"), token);
        program.setProcessEnvironment(environment);
        program.startDetached();
    };
    // With it the new window may come to the front.
    if (QWindow *window = m_window->windowHandle(); window && window->isActive()) {
        KWaylandExtras::xdgActivationToken(window, QStringLiteral("org.halelinux.center")).then(this, start);
    } else {
        start({});
    }
}

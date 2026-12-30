// hale-settings: KDE's settings under one roof that looks like the desktop around it.
//
//   hale-settings [PAGE] [--args WORDS]     PAGE is the id of a page, such as kcm_kscreen, or "search:words"
#include "window.h"

#include <KDBusService>
#include <KWindowSystem>

#include <QApplication>
#include <QCommandLineParser>
#include <QIcon>
#include <QLocale>
#include <QQuickStyle>
#include <QTimer>

namespace
{
struct Wish {
    QString where;
    QStringList arguments;
};

Wish understood(const QStringList &line, bool alone)
{
    QCommandLineParser parser;
    const QCommandLineOption arguments(QStringLiteral("args"), QStringLiteral("Words for the page"), QStringLiteral("words"));
    parser.addOption(arguments);
    parser.addPositionalArgument(QStringLiteral("page"), QStringLiteral("The page to open, or \"search:words\""), QStringLiteral("[page]"));
    if (alone) {
        parser.addHelpOption();
        parser.process(line);
    } else {
        parser.parse(line);
    }
    return {parser.positionalArguments().value(0), parser.value(arguments).split(QLatin1Char(' '), Qt::SkipEmptyParts)};
}
}

int main(int argc, char **argv)
{
    qputenv("KDE_KIRIGAMI_FORMS_STYLE", "flat"); // as in KDE's own window; in boxes long lines run over the edge
    QApplication app(argc, argv);
    // Together they are the name on the bus: org.halelinux.settings.
    app.setOrganizationDomain(QStringLiteral("halelinux.org"));
    app.setApplicationName(QStringLiteral("settings"));
    app.setDesktopFileName(QStringLiteral("org.halelinux.settings"));
    app.setApplicationDisplayName(QLocale().language() == QLocale::Turkish ? QStringLiteral("Ayarlar") : QStringLiteral("Settings"));
    app.setWindowIcon(QIcon::fromTheme(QStringLiteral("org.halelinux.settings"), QIcon::fromTheme(QStringLiteral("preferences-system"))));
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
        QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
    }
    const Wish wish = understood(app.arguments(), true);
    const KDBusService service(KDBusService::Unique); // a second one hands over its wish here and ends

    Window window;
    QObject::connect(&service, &KDBusService::activateRequested, &window, [&window](const QStringList &line) {
        window.show();
        KWindowSystem::updateStartupId(window.windowHandle());
        window.raise();
        KWindowSystem::activateWindow(window.windowHandle());
        // Later, because it may ask something, and the second one waits for the end of this.
        QTimer::singleShot(0, &window, [&window, wish = understood(line, false)] { window.go(wish.where, wish.arguments); });
    });
    if (!window.go(wish.where, wish.arguments)) {
        return 0;
    }
    window.show();
    return app.exec();
}

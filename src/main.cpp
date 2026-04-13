#include <QApplication>
#include <QTranslator>
#include <QLocale>
#include <QFile>
#include <QQmlEngine>
#include <QQuickImageProvider>
#include <QIcon>

#include "statusbar.h"
#include "controlcenterdialog.h"
#include "systemtray/systemtraymodel.h"
#include "appmenu/appmenumodel.h"
#include "appmenu/appmenuapplet.h"
#include "poweractions.h"
#include "notifications.h"
#include "backgroundhelper.h"
#include "appearance.h"
#include "brightness.h"
#include "battery.h"
#include "volume.h"

class IconThemeProvider : public QQuickImageProvider
{
public:
    IconThemeProvider() : QQuickImageProvider(QQuickImageProvider::Pixmap) {}
    QPixmap requestPixmap(const QString &id, QSize *size, const QSize &requestedSize) override
    {
        int w = requestedSize.width() > 0 ? requestedSize.width() : 32;
        int h = requestedSize.height() > 0 ? requestedSize.height() : 32;
        if (size) *size = QSize(w, h);
        QIcon icon = QIcon::fromTheme(id);
        return icon.pixmap(w, h);
    }
};

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    const char *uri = "Cutefish.StatusBar";
    qmlRegisterType<SystemTrayModel>(uri, 1, 0, "SystemTrayModel");
    qmlRegisterType<ControlCenterDialog>(uri, 1, 0, "ControlCenterDialog");
    qmlRegisterType<Appearance>(uri, 1, 0, "Appearance");
    qmlRegisterType<Brightness>(uri, 1, 0, "Brightness");
    qmlRegisterType<Battery>(uri, 1, 0, "Battery");
    qmlRegisterType<AppMenuModel>(uri, 1, 0, "AppMenuModel");
    qmlRegisterType<AppMenuApplet>(uri, 1, 0, "AppMenuApplet");
    qmlRegisterType<PowerActions>(uri, 1, 0, "PowerActions");
    qmlRegisterType<Notifications>(uri, 1, 0, "Notifications");
    qmlRegisterType<BackgroundHelper>(uri, 1, 0, "BackgroundHelper");
    qmlRegisterSingletonType<VolumeManager>(uri, 1, 0, "VolumeManager",
        [](QQmlEngine *, QJSEngine *) -> QObject * {
            return VolumeManager::self();
        });

    QString qmFilePath = QStringLiteral("/usr/share/cutefish-statusbar/translations/%1.qm")
                         .arg(QLocale::system().name());
    if (QFile::exists(qmFilePath)) {
        QTranslator *translator = new QTranslator(QApplication::instance());
        if (translator->load(qmFilePath))
            QGuiApplication::installTranslator(translator);
        else
            translator->deleteLater();
    }

    StatusBar bar;
    bar.engine()->addImageProvider(QStringLiteral("icontheme"), new IconThemeProvider);

    if (!QDBusConnection::sessionBus().registerService(QStringLiteral("com.cutefish.Statusbar")))
        return -1;

    if (!QDBusConnection::sessionBus().registerObject(QStringLiteral("/Statusbar"), &bar))
        return -1;

    return app.exec();
}

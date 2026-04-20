#include <QApplication>
#include <QTranslator>
#include <QLocale>
#include <QFile>
#include <QQmlEngine>
#include <QQuickImageProvider>
#include <QDir>
#include <QFileInfo>
#include <QSettings>

#include "statusbar.h"
#include "controlcenterdialog.h"
#include "systemtray/systemtraymodel.h"
#include "appmenu/appmenumodel.h"
#include "appmenu/appmenuapplet.h"
#include "poweractions.h"
#include "notifications.h"
#include "backgroundhelper.h"
#include "processprovider.h"
#include "appearance.h"
#include "brightness.h"
#include "battery.h"
#include "volume.h"

class IconThemeProvider : public QQuickImageProvider
{
public:
    IconThemeProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override
    {
        int w = requestedSize.width()  > 0 ? requestedSize.width()  : 32;
        int h = requestedSize.height() > 0 ? requestedSize.height() : 32;
        if (size) *size = QSize(w, h);

        QString path;
        QStringList baseDirs = {QDir::homePath() + "/.local/share/icons",
                                "/usr/share/icons"};
        QSettings cfg(QDir::homePath() + "/.config/cutefishos/theme.conf",
                       QSettings::IniFormat);
        QString theme = cfg.value("IconTheme", "hicolor").toString();
        for (const QString &base : {theme, QString("hicolor")}) {
            for (const QString &bd : baseDirs) {
                for (const QString &sub : {
                                           QString("%1x%1/apps").arg(w),
                                           QString("%1x%1/status").arg(w),
                                           QString("%1x%1/devices").arg(w),
                                           QString("%1x%1/actions").arg(w),
                                           QString("scalable/apps"),
                                           QString("scalable/status"),
                                           QString("scalable/devices"),
                                           QString("scalable/actions"),
                                           QString("status/symbolic"),
                                           QString("devices/symbolic"),
                                           QString("actions/symbolic"),
                                           QString("apps/scalable"),
                                           QString("status/%1").arg(w),
                                           QString("devices/%1").arg(w)
                                           }) {
                    for (const QString &ext : {"svg","png","xpm"}) {
                        QString p = bd+"/"+base+"/"+sub+"/"+id+"."+ext;
                        if (QFileInfo::exists(p)) { path = p; break; }
                    }
                    if (!path.isEmpty()) break;
                }
                if (!path.isEmpty()) break;
            }
            if (!path.isEmpty()) break;
        }

        if (path.isEmpty()) return QImage();
        QImage img(path);
        if (img.isNull()) return QImage();
        return img.scaled(w, h, Qt::KeepAspectRatio, Qt::SmoothTransformation);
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
    qmlRegisterType<ProcessProvider>(uri, 1, 0, "ProcessProvider");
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

#include "statusbar.h"
#include "battery.h"
#include "processprovider.h"
#include "appmenu/appmenu.h"
#include "statusbaradaptor.h"

#include <QQmlEngine>
#include <QQmlContext>
#include <QDBusConnection>
#include <QApplication>
#include <QSettings>
#include <QDir>
#include <QScreen>

#include <LayerShellQt/Window>

StatusBar::StatusBar(QQuickView *parent)
    : QQuickView(parent)
    , m_acticity(new Activity)
{
    QSettings settings(QStringLiteral("cutefishos"), QStringLiteral("locale"));
    m_twentyFourTime = settings.value(QStringLiteral("twentyFour"), false).toBool();

    setFlags(Qt::FramelessWindowHint | Qt::WindowDoesNotAcceptFocus);
    setColor(Qt::transparent);

    auto layerShell = LayerShellQt::Window::get(this);
    layerShell->setLayer(LayerShellQt::Window::LayerTop);
    LayerShellQt::Window::Anchors anchors;
    anchors.setFlag(LayerShellQt::Window::AnchorTop);
    anchors.setFlag(LayerShellQt::Window::AnchorLeft);
    anchors.setFlag(LayerShellQt::Window::AnchorRight);
    layerShell->setAnchors(anchors);
    layerShell->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
    // exclusiveZone 在 updateGeometry() 里动态设置

    new StatusbarAdaptor(this);
    new AppMenu(this);

    engine()->rootContext()->setContextProperty(QStringLiteral("StatusBar"), this);
    engine()->rootContext()->setContextProperty(QStringLiteral("acticity"), m_acticity);
    engine()->rootContext()->setContextProperty(QStringLiteral("process"), new ProcessProvider);
    engine()->rootContext()->setContextProperty(QStringLiteral("battery"), Battery::self());

    setSource(QUrl(QStringLiteral("qrc:/qml/main.qml")));
    setResizeMode(QQuickView::SizeRootObjectToView);
    setScreen(qApp->primaryScreen());
    updateGeometry();
    setVisible(true);

    connect(screen(), &QScreen::virtualGeometryChanged, this, &StatusBar::updateGeometry);
    connect(screen(), &QScreen::geometryChanged, this, &StatusBar::updateGeometry);
    connect(qGuiApp, &QGuiApplication::primaryScreenChanged, this, &StatusBar::onPrimaryScreenChanged);
}

QRect StatusBar::screenRect() { return m_screenRect; }
bool StatusBar::twentyFourTime() { return m_twentyFourTime; }

QString StatusBar::wallpaperPath()
{
    QSettings themeConf(QDir::homePath() + "/.config/cutefishos/theme.conf",
                        QSettings::IniFormat);
    themeConf.beginGroup("General");
    QString wp = themeConf.value("Wallpaper",
        "/usr/share/backgrounds/cutefishos/wallpaper-7.jpg").toString();
    themeConf.endGroup();
    return wp;
}

void StatusBar::setBatteryPercentage(bool enabled)
{
    Battery::self()->setShowPercentage(enabled);
}

void StatusBar::setTwentyFourTime(bool t)
{
    if (m_twentyFourTime != t) {
        m_twentyFourTime = t;
        emit twentyFourTimeChanged();
    }
}

void StatusBar::updateGeometry()
{
    const QRect rect = screen()->geometry();
    if (m_screenRect != rect) {
        m_screenRect = rect;
        emit screenRectChanged();
    }
    const int barHeight = 25;
    setGeometry(QRect(rect.x(), rect.y(), rect.width(), barHeight));
    // exclusiveZone 单位与 LayerShell 协议一致：用逻辑像素
    // 乘以 devicePixelRatio() 兼容将物理像素上报给 compositor 的版本
    auto *layerShell = LayerShellQt::Window::get(this);
    if (layerShell)
        layerShell->setExclusiveZone(barHeight);  // 逻辑像素，compositor 自行处理 DPR
    updateViewStruts();
}

void StatusBar::updateViewStruts()
{
    // exclusiveZone 已在 updateGeometry() 里动态设置，此处留空
}

void StatusBar::initState() {}

void StatusBar::onPrimaryScreenChanged(QScreen *screen)
{
    disconnect(this->screen(), nullptr, this, nullptr);
    setScreen(screen);
    updateGeometry();
    connect(screen, &QScreen::virtualGeometryChanged, this, &StatusBar::updateGeometry);
    connect(screen, &QScreen::geometryChanged, this, &StatusBar::updateGeometry);
}

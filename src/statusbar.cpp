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
    layerShell->setExclusiveZone(25);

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
    setGeometry(QRect(rect.x(), rect.y(), rect.width(), 25));
    updateViewStruts();
}

void StatusBar::updateViewStruts()
{
    // exclusiveZone 已在构造函数里设好，这里无需重复设置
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

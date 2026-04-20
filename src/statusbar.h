#ifndef STATUSBAR_H
#define STATUSBAR_H

#include <QQuickView>
#include <QScreen>
#include "activity.h"

class StatusBar : public QQuickView
{
    Q_OBJECT
    Q_PROPERTY(QRect screenRect READ screenRect NOTIFY screenRectChanged)
    Q_PROPERTY(bool twentyFourTime READ twentyFourTime NOTIFY twentyFourTimeChanged)
    Q_PROPERTY(QString wallpaperPath READ wallpaperPath NOTIFY wallpaperPathChanged)

public:
    explicit StatusBar(QQuickView *parent = nullptr);

    QRect screenRect();
    bool twentyFourTime();
    QString wallpaperPath();

    void setBatteryPercentage(bool enabled);
    void setTwentyFourTime(bool t);

    void updateGeometry();
    void updateViewStruts();

signals:
    void screenRectChanged();
    void launchPadChanged();
    void twentyFourTimeChanged();
    void wallpaperPathChanged();

private slots:
    void initState();
    void onPrimaryScreenChanged(QScreen *screen);

private:
    QRect m_screenRect;
    Activity *m_acticity;
    bool m_twentyFourTime;
};

#endif // STATUSBAR_H

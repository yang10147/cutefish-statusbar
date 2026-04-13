#ifndef ACTIVITY_H
#define ACTIVITY_H
#include <QObject>
#include "capplications.h"

class Activity : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString title READ title NOTIFY titleChanged)
    Q_PROPERTY(QString icon READ icon NOTIFY iconChanged)
    Q_PROPERTY(bool launchPad READ launchPad NOTIFY launchPadChanged)

public:
    explicit Activity(QObject *parent = nullptr);

    bool launchPad() const;
    QString title() const;
    QString icon() const;

    Q_INVOKABLE void close();
    Q_INVOKABLE void minimize();
    Q_INVOKABLE void restore();
    Q_INVOKABLE void maximize();
    Q_INVOKABLE void toggleMaximize();
    Q_INVOKABLE void move();

signals:
    void titleChanged();
    void iconChanged();
    void launchPadChanged();

private:
    void clearTitle();
    void clearIcon();

    CApplications *m_cApps;
    QString m_title;
    QString m_icon;
    QString m_windowClass;
    quint32 m_pid = 0;
    bool m_launchPad = false;
};
#endif // ACTIVITY_H

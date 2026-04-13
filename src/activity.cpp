#include "activity.h"

Activity::Activity(QObject *parent)
    : QObject(parent)
    , m_launchPad(false)
    , m_cApps(CApplications::self())
{
}

bool Activity::launchPad() const { return m_launchPad; }
QString Activity::title() const { return m_title; }
QString Activity::icon() const { return m_icon; }

void Activity::close() {}
void Activity::minimize() {}
void Activity::restore() {}
void Activity::maximize() {}
void Activity::toggleMaximize() {}
void Activity::move() {}
void Activity::clearTitle() { m_title.clear(); emit titleChanged(); }
void Activity::clearIcon() { m_icon.clear(); emit iconChanged(); }

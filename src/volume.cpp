/*
 * Copyright (C) 2021 CutefishOS Team.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * any later version.
 *
 * Wayland 移植改动：
 * 原实现依赖 com.cutefish.Settings /Audio DBus 接口，该接口从未实现。
 * 改为直接调用 pactl 命令行，与 cutefish-settings Sound 页面使用同一音频栈。
 */

#include "volume.h"

#include <QProcess>
#include <QRegularExpression>
#include <QTimer>

static VolumeManager *SELF = nullptr;

VolumeManager *VolumeManager::self()
{
    if (!SELF)
        SELF = new VolumeManager;
    return SELF;
}

VolumeManager::VolumeManager(QObject *parent)
    : QObject(parent)
    , m_isValid(true)   // pactl 始终可用，直接标记 valid
    , m_isMute(false)
    , m_volume(50)
{
    // 启动时读取当前状态
    refreshStatus();

    // 每 2 秒同步一次（捕获外部音量变化，如媒体键）
    QTimer *timer = new QTimer(this);
    timer->setInterval(2000);
    timer->setSingleShot(false);
    connect(timer, &QTimer::timeout, this, &VolumeManager::refreshStatus);
    timer->start();
}

bool VolumeManager::isValid() const { return m_isValid; }
bool VolumeManager::isMute()  const { return m_isMute;  }
int  VolumeManager::volume()  const { return m_volume;  }

QString VolumeManager::iconName() const
{
    if (m_volume <= 0 || m_isMute)
        return QStringLiteral("audio-volume-muted-symbolic");
    else if (m_volume <= 25)
        return QStringLiteral("audio-volume-low-symbolic");
    else if (m_volume <= 75)
        return QStringLiteral("audio-volume-medium-symbolic");
    else
        return QStringLiteral("audio-volume-high-symbolic");
}

// pactl get-sink-volume @DEFAULT_SINK@ の出力例：
//   Volume: front-left: 39322 /  60% / -13.06 dB,   front-right: ...
void VolumeManager::refreshStatus()
{
    // --- 音量 ---
    QProcess *pv = new QProcess(this);
    connect(pv, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            this, [this, pv](int, QProcess::ExitStatus) {
        QString out = pv->readAllStandardOutput();
        pv->deleteLater();

        // 取第一个百分数
        QRegularExpression re(R"((\d+)%)");
        auto m = re.match(out);
        if (m.hasMatch()) {
            int vol = m.captured(1).toInt();
            if (m_volume != vol) {
                m_volume = vol;
                emit volumeChanged();
            }
        }
    });
    pv->start("pactl", {"get-sink-volume", "@DEFAULT_SINK@"});

    // --- 静音 ---
    QProcess *pm = new QProcess(this);
    connect(pm, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            this, [this, pm](int, QProcess::ExitStatus) {
        QString out = pm->readAllStandardOutput().trimmed();
        pm->deleteLater();

        // 输出为 "yes" 或 "no"
        bool mute = out.contains("yes");
        if (m_isMute != mute) {
            m_isMute = mute;
            emit muteChanged();
            emit volumeChanged(); // 更新图标
        }
    });
    pm->start("pactl", {"get-sink-mute", "@DEFAULT_SINK@"});
}

void VolumeManager::setVolume(int value)
{
    value = qBound(0, value, 100);
    QProcess::startDetached("pactl",
        {"set-sink-volume", "@DEFAULT_SINK@", QString::number(value) + "%"});
    // 乐观更新，不等 2 秒轮询
    if (m_volume != value) {
        m_volume = value;
        emit volumeChanged();
    }
}

void VolumeManager::setMute(bool mute)
{
    QProcess::startDetached("pactl",
        {"set-sink-mute", "@DEFAULT_SINK@", mute ? "1" : "0"});
    if (m_isMute != mute) {
        m_isMute = mute;
        emit muteChanged();
        emit volumeChanged();
    }
}

void VolumeManager::toggleMute()
{
    setMute(!m_isMute);
}

// 以下槽函数保留签名（头文件声明），实现为空（不再走 DBus）
void VolumeManager::onDBusVolumeChanged(int) {}
void VolumeManager::onDBusMuteChanged(bool)  {}

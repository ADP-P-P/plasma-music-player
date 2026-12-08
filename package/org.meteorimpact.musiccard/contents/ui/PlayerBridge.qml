import QtQuick

import org.kde.plasma.private.mpris as Mpris

// PlayerBridge：封装 KMPRIS 的 Mpris2Model，管理多音源列表与当前聚焦播放器。
// - 过滤掉 Mpris2Model 第 0 行的 Multiplexer（避免新音源开播时强行覆盖当前应用）
// - 按接入先后固定音源顺序，除非当前应用退出或用户手动切换，否则不自动跳走
// - 进度用本地插值平滑推进，拖进度条时不抖
Item {
    id: bridge
    visible: false
    width: 0
    height: 0

    // 供离屏 gallery 注入多音源预览数据；正式运行时为空
    property var mockPlayers: null

    // ---- 播放器列表与当前选择 ----
    readonly property var model: mprisModel
    Mpris.Mpris2Model { id: mprisModel }

    property var players: []
    property int activePlayerIndex: -1
    property var _selectedContainer: null
    property bool _startupSettling: true

    readonly property int playerCount: players.length
    readonly property var player: _selectedContainer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property int playbackStatus: hasPlayer ? player.playbackStatus : Mpris.PlaybackStatus.Unknown
    readonly property bool playing: playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool paused: playbackStatus === Mpris.PlaybackStatus.Paused

    readonly property string track: hasPlayer ? (player.track || "") : ""
    readonly property string artist: hasPlayer ? (player.artist || "") : ""
    readonly property string album: hasPlayer ? (player.album || "") : ""
    readonly property string artUrl: hasPlayer ? (player.artUrl || "") : ""
    readonly property string identity: hasPlayer ? (player.identity || "") : ""
    readonly property string desktopEntry: hasPlayer ? (player.desktopEntry || "") : ""
    readonly property string iconName: hasPlayer ? (player.iconName || player.desktopEntry || "") : ""

    property int _propTick: 0
    readonly property real lengthSec: hasPlayer ? Math.max(0, player.length / 1000000) : 0
    readonly property real volume: { const _ = bridge._propTick; return hasPlayer ? player.volume : 0; }
    readonly property int loopStatus: { const _ = bridge._propTick; return hasPlayer ? player.loopStatus : Mpris.LoopStatus.Unknown; }
    readonly property int shuffleStatus: { const _ = bridge._propTick; return hasPlayer ? player.shuffle : Mpris.ShuffleStatus.Unknown; }

    readonly property bool canControl: hasPlayer && player.canControl
    readonly property bool canSeek: hasPlayer && player.canSeek
    readonly property bool canGoNext: hasPlayer && player.canGoNext
    readonly property bool canGoPrevious: hasPlayer && player.canGoPrevious
    readonly property bool canRaise: hasPlayer && player.canRaise

    // 启动初期各 MPRIS 服务的 DBus 属性是异步返回的；留一个很短的窗口挑出真正正在播的源，
    // 窗口结束后即完全锁定焦点，新开音源绝不抢占。
    Timer {
        id: startupTimer
        interval: 800
        running: true
        repeat: false
        onTriggered: bridge._startupSettling = false
    }

    Instantiator {
        id: rowTracker
        model: mprisModel
        delegate: QtObject {
            readonly property int rowIndex: index
            readonly property bool mux: model.isMultiplexer === true
            readonly property var playerContainer: model.container
            readonly property string playerIdentity: model.identity || ""
            readonly property string playerIconName: model.iconName || ""
            readonly property string playerDesktopEntry: model.desktopEntry || ""
            readonly property int status: model.playbackStatus !== undefined
                ? model.playbackStatus
                : Mpris.PlaybackStatus.Unknown
            readonly property string playerTrack: model.track || ""
            readonly property string playerArtUrl: model.artUrl || ""

            onMuxChanged: bridge._scheduleRebuild()
            onPlayerContainerChanged: bridge._scheduleRebuild()
            onPlayerIdentityChanged: bridge._scheduleRebuild()
            onPlayerIconNameChanged: bridge._scheduleRebuild()
            onPlayerDesktopEntryChanged: bridge._scheduleRebuild()
            onStatusChanged: bridge._scheduleRebuild()
            onPlayerTrackChanged: if (bridge._startupSettling) bridge._scheduleRebuild()
            onPlayerArtUrlChanged: if (bridge._startupSettling) bridge._scheduleRebuild()
        }
        onObjectAdded: bridge._scheduleRebuild()
        onObjectRemoved: bridge._scheduleRebuild()
    }

    onMockPlayersChanged: bridge._scheduleRebuild()
    Component.onCompleted: bridge._scheduleRebuild()

    function useful(p) {
        return p && ((p.track && p.track.length > 0)
            || (p.artist && p.artist.length > 0)
            || (p.artUrl && p.artUrl.length > 0));
    }

    function _pickPreferredIndex(list, fallbackIdx) {
        for (let i = 0; i < list.length; ++i) {
            if (list[i].playing) {
                return i;
            }
        }
        for (let i = 0; i < list.length; ++i) {
            if (list[i].playbackStatus === Mpris.PlaybackStatus.Paused && useful(list[i].container)) {
                return i;
            }
        }
        for (let i = 0; i < list.length; ++i) {
            if (useful(list[i].container)) {
                return i;
            }
        }
        if (fallbackIdx >= 0 && fallbackIdx < list.length) {
            return fallbackIdx;
        }
        return 0;
    }

    function _scheduleRebuild() {
        Qt.callLater(bridge._rebuildPlayers);
    }

    function _rebuildPlayers() {
        const list = [];
        if (bridge.mockPlayers && bridge.mockPlayers.length > 0) {
            for (let i = 0; i < bridge.mockPlayers.length; ++i) {
                const mp = bridge.mockPlayers[i];
                list.push({
                    container: mp,
                    modelIndex: -1,
                    identity: mp.identity || mp.desktopEntry || "",
                    iconName: mp.iconName || mp.desktopEntry || "",
                    desktopEntry: mp.desktopEntry || "",
                    playbackStatus: mp.playbackStatus !== undefined ? mp.playbackStatus : Mpris.PlaybackStatus.Paused,
                    playing: mp.playbackStatus === Mpris.PlaybackStatus.Playing,
                    brandColor: mp.brandColor || ""
                });
            }
        } else {
            for (let i = 0; i < rowTracker.count; ++i) {
                const item = rowTracker.objectAt(i);
                if (!item || item.mux || !item.playerContainer) {
                    continue;
                }
                list.push({
                    container: item.playerContainer,
                    modelIndex: item.rowIndex,
                    identity: item.playerIdentity || item.playerDesktopEntry || "",
                    iconName: item.playerIconName || item.playerDesktopEntry || "",
                    desktopEntry: item.playerDesktopEntry || "",
                    playbackStatus: item.status,
                    playing: item.status === Mpris.PlaybackStatus.Playing,
                    brandColor: ""
                });
            }
        }

        if (list.length === 0) {
            bridge._selectedContainer = null;
            bridge.activePlayerIndex = -1;
            bridge.players = [];
            return;
        }

        let chosenIdx = -1;
        for (let i = 0; i < list.length; ++i) {
            if (list[i].container === bridge._selectedContainer) {
                chosenIdx = i;
                break;
            }
        }

        if (chosenIdx < 0) {
            // 初始进入或原聚焦播放器已退出：挑一个最合适的音源接管
            chosenIdx = bridge._pickPreferredIndex(list, Math.min(Math.max(0, bridge.activePlayerIndex), list.length - 1));
        } else if (bridge._startupSettling && !list[chosenIdx].playing) {
            // 仅在刚启动的短暂异步初始化窗口内：若初选音源并未在播（或还是空通道），优先对齐到正在播或已有曲目的真实音源
            let betterIdx = -1;
            for (let i = 0; i < list.length; ++i) {
                if (list[i].playing) {
                    betterIdx = i;
                    bridge._startupSettling = false;
                    break;
                }
                if (betterIdx < 0 && !useful(list[chosenIdx].container) && useful(list[i].container)) {
                    betterIdx = i;
                }
            }
            if (betterIdx >= 0) {
                chosenIdx = betterIdx;
            }
        }

        const chosen = list[chosenIdx];
        const changed = bridge._selectedContainer !== chosen.container;
        bridge._selectedContainer = chosen.container;
        bridge.activePlayerIndex = chosenIdx;
        bridge.players = list;

        if (chosen.modelIndex >= 0 && mprisModel.currentIndex !== chosen.modelIndex) {
            mprisModel.currentIndex = chosen.modelIndex;
        }
        if (changed) {
            bridge.syncPosition();
        }
    }

    function selectPlayer(idx) {
        if (idx < 0 || idx >= bridge.players.length) {
            return;
        }
        bridge._startupSettling = false;
        const chosen = bridge.players[idx];
        const changed = bridge._selectedContainer !== chosen.container;
        bridge._selectedContainer = chosen.container;
        bridge.activePlayerIndex = idx;
        if (chosen.modelIndex >= 0 && mprisModel.currentIndex !== chosen.modelIndex) {
            mprisModel.currentIndex = chosen.modelIndex;
        }
        if (changed) {
            bridge.syncPosition();
        }
    }

    function cyclePlayer(step) {
        const n = bridge.players.length;
        if (n <= 1 || step === 0) {
            return;
        }
        const cur = bridge.activePlayerIndex >= 0 ? bridge.activePlayerIndex : 0;
        const delta = step > 0 ? 1 : -1;
        const nextIdx = ((cur + delta) % n + n) % n;
        bridge.selectPlayer(nextIdx);
    }

    // 滚轮切换节流：首次拨动立即响应（兼容 KDE 调低滚轮速度或 Wayland 小步长），连续滑动累积满阈值再切下一格
    property real _wheelAccum: 0
    property bool _wheelPrimed: true
    Timer {
        id: wheelResetTimer
        interval: 220
        repeat: false
        onTriggered: {
            bridge._wheelAccum = 0;
            bridge._wheelPrimed = true;
        }
    }

    function wheelSwitch(angleDeltaY) {
        if (bridge.players.length <= 1 || angleDeltaY === 0) {
            return;
        }
        if ((bridge._wheelAccum > 0 && angleDeltaY < 0) || (bridge._wheelAccum < 0 && angleDeltaY > 0)) {
            bridge._wheelAccum = 0;
            bridge._wheelPrimed = true;
        }
        bridge._wheelAccum += angleDeltaY;
        wheelResetTimer.restart();

        if (bridge._wheelPrimed) {
            if (Math.abs(bridge._wheelAccum) >= 18) {
                const step = bridge._wheelAccum > 0 ? -1 : 1;
                bridge._wheelPrimed = false;
                bridge._wheelAccum = 0;
                bridge.cyclePlayer(step);
            }
            return;
        }

        while (Math.abs(bridge._wheelAccum) >= 100) {
            const step = bridge._wheelAccum > 0 ? -1 : 1;
            bridge._wheelAccum += (bridge._wheelAccum > 0 ? -100 : 100);
            bridge.cyclePlayer(step);
        }
    }

    // ---- 进度插值 ----
    property real _baseSec: 0
    property real _baseStamp: 0
    property bool _seeking: false
    property real _seekPreview: 0
    property int tick: 0

    readonly property real rate: (hasPlayer && player.rate > 0) ? player.rate : 1
    readonly property real positionSec: {
        const _ = bridge.tick;
        if (!bridge.hasPlayer) {
            return 0;
        }
        if (bridge._seeking) {
            return bridge._seekPreview;
        }
        if (!bridge.playing) {
            return Math.max(0, (bridge.player.position || 0) / 1000000);
        }
        const elapsed = (Date.now() - bridge._baseStamp) / 1000 * bridge.rate;
        const pos = bridge._baseSec + elapsed;
        return bridge.lengthSec > 0 ? Math.min(bridge.lengthSec, Math.max(0, pos)) : Math.max(0, pos);
    }
    readonly property real progress: (bridge.lengthSec > 0) ? Math.max(0, Math.min(1, bridge.positionSec / bridge.lengthSec)) : 0

    function syncPosition() {
        if (!bridge.hasPlayer) {
            bridge._baseSec = 0;
            bridge._baseStamp = Date.now();
            return;
        }
        bridge._baseSec = Math.max(0, (bridge.player.position || 0) / 1000000);
        bridge._baseStamp = Date.now();
    }

    Timer {
        interval: 250
        repeat: true
        running: bridge.playing && !bridge._seeking
        onTriggered: bridge.tick++
    }

    Connections {
        target: (bridge.mockPlayers && bridge.mockPlayers.length > 0) ? null : bridge.player
        ignoreUnknownSignals: true
        function onPositionChanged() { if (!bridge._seeking) bridge.syncPosition() }
        function onMetadataChanged() { bridge.syncPosition() }
        function onPlaybackStatusChanged() { bridge.syncPosition(); bridge._scheduleRebuild() }
    }

    onPlayerChanged: bridge.syncPosition()

    // ---- 控制 ----
    function playPause() {
        if (bridge.hasPlayer && bridge.canControl && bridge.player.PlayPause) {
            bridge.player.PlayPause();
        }
    }

    function next() {
        if (bridge.hasPlayer && bridge.canGoNext && bridge.player.Next) {
            bridge.player.Next();
        }
    }

    function previous() {
        if (bridge.hasPlayer && bridge.canGoPrevious && bridge.player.Previous) {
            bridge.player.Previous();
        }
    }

    function raisePlayer() {
        if (bridge.hasPlayer && bridge.canRaise && bridge.player.Raise) {
            bridge.player.Raise();
        }
    }

    function cycleLoop() {
        if (!bridge.hasPlayer) {
            return;
        }
        const order = [Mpris.LoopStatus.None, Mpris.LoopStatus.Playlist, Mpris.LoopStatus.Track];
        let idx = order.indexOf(bridge.player.loopStatus);
        if (idx < 0) {
            idx = 0;
        }
        bridge.player.loopStatus = order[(idx + 1) % order.length];
    }

    function toggleShuffle() {
        if (!bridge.hasPlayer) {
            return;
        }
        bridge.player.shuffle = (bridge.player.shuffle === Mpris.ShuffleStatus.On)
            ? Mpris.ShuffleStatus.Off
            : Mpris.ShuffleStatus.On;
    }

    property real _lastVolume: 0.5

    function setVolume(v) {
        if (!bridge.hasPlayer) {
            return;
        }
        bridge.player.volume = Math.max(0, Math.min(1, v));
        bridge._propTick++;
    }

    function changeVolume(delta) {
        if (!bridge.hasPlayer) {
            return;
        }
        if (bridge.player.volume > 0.001) {
            bridge._lastVolume = bridge.player.volume;
        }
        if (typeof bridge.player.changeVolume === "function") {
            bridge.player.changeVolume(delta, true);
        } else {
            bridge.setVolume(bridge.player.volume + delta);
        }
        bridge._propTick++;
    }

    function toggleMute() {
        if (!bridge.hasPlayer) {
            return;
        }
        if (bridge.player.volume > 0.001) {
            bridge._lastVolume = bridge.player.volume;
            bridge.player.volume = 0;
        } else {
            bridge.player.volume = bridge._lastVolume > 0.001 ? bridge._lastVolume : 0.5;
        }
        bridge._propTick++;
    }

    function beginSeek() {
        bridge._seeking = true;
        bridge._seekPreview = bridge.positionSec;
    }

    function previewSeek(sec) {
        bridge._seekPreview = Math.max(0, Math.min(bridge.lengthSec > 0 ? bridge.lengthSec : sec, sec));
    }

    function commitSeek(sec) {
        bridge._seeking = false;
        if (bridge.hasPlayer && bridge.canSeek) {
            bridge.player.position = Math.round(Math.max(0, sec) * 1000000);
        }
        bridge.syncPosition();
    }
}

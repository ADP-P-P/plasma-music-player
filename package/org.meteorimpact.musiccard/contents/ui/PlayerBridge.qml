import QtQuick

import org.kde.plasma.private.mpris as Mpris

// PlayerBridge：把 KMPRIS 的 Mpris2Model 包成一个"跟当前正在播放的播放器"的对象。
// - 自动在多个 MPRIS 播放器里挑正在播放的那个（KMPRIS 默认只给第 0 个）
// - 进度用本地插值平滑推进，拖进度条时不抖
Item {
    id: bridge
    visible: false
    width: 0
    height: 0

    // ---- 播放器选择 ----
    readonly property var model: mprisModel
    Mpris.Mpris2Model { id: mprisModel }

    readonly property var player: mprisModel.currentPlayer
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

    readonly property real lengthSec: hasPlayer ? Math.max(0, player.length / 1000000) : 0
    readonly property real volume: hasPlayer ? player.volume : 0
    readonly property int loopStatus: hasPlayer ? player.loopStatus : Mpris.LoopStatus.Unknown
    readonly property int shuffleStatus: hasPlayer ? player.shuffle : Mpris.ShuffleStatus.Unknown

    readonly property bool canControl: hasPlayer && player.canControl
    readonly property bool canSeek: hasPlayer && player.canSeek
    readonly property bool canGoNext: hasPlayer && player.canGoNext
    readonly property bool canGoPrevious: hasPlayer && player.canGoPrevious
    readonly property bool canRaise: hasPlayer && player.canRaise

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
            return Math.max(0, bridge.player.position / 1000000);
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
        bridge._baseSec = Math.max(0, bridge.player.position / 1000000);
        bridge._baseStamp = Date.now();
    }

    Timer {
        interval: 250
        repeat: true
        running: bridge.playing && !bridge._seeking
        onTriggered: bridge.tick++
    }

    // 只在"当前播放器没在播"时轮询，避免一直切 currentIndex
    Timer {
        interval: 2000
        repeat: true
        running: !bridge.playing
        onTriggered: bridge.refreshSelection()
    }

    Connections {
        target: mprisModel
        function onRowsInserted() { bridge.refreshSelection() }
        function onRowsRemoved() { bridge.refreshSelection() }
        function onModelReset() { bridge.refreshSelection() }
    }

    Connections {
        target: bridge.player
        function onPositionChanged() { if (!bridge._seeking) bridge.syncPosition() }
        function onMetadataChanged() { bridge.syncPosition() }
        function onPlaybackStatusChanged() { bridge.syncPosition(); bridge.refreshSelection() }
    }

    onPlayerChanged: bridge.syncPosition()

    // 选播放器的策略：
    // 1) 有正在播放的 → 选它
    // 2) 没在播 → 优先保留当前这个（暂停中、有真实曲目的），别切到一个空的 Stopped 播放器
    // 3) 都没有 → 选第一个有曲目信息的
    function useful(p) {
        return p && (p.track.length > 0 || p.artist.length > 0 || p.artUrl.length > 0);
    }

    function refreshSelection() {
        const n = mprisModel.rowCount();
        if (n <= 0) {
            return;
        }
        const cur = mprisModel.currentPlayer;
        if (cur && cur.playbackStatus === Mpris.PlaybackStatus.Playing) {
            return;
        }
        if (useful(cur)) {
            return;
        }
        const original = mprisModel.currentIndex;
        let playingIndex = -1;
        let pausedIndex = -1;
        let usefulIndex = -1;
        for (let i = 0; i < n; ++i) {
            mprisModel.currentIndex = i;
            const p = mprisModel.currentPlayer;
            if (!p) {
                continue;
            }
            if (p.playbackStatus === Mpris.PlaybackStatus.Playing && playingIndex < 0) {
                playingIndex = i;
            }
            if (p.playbackStatus === Mpris.PlaybackStatus.Paused && useful(p) && pausedIndex < 0) {
                pausedIndex = i;
            }
            if (useful(p) && usefulIndex < 0) {
                usefulIndex = i;
            }
        }
        if (playingIndex >= 0) {
            mprisModel.currentIndex = playingIndex;
        } else if (pausedIndex >= 0) {
            mprisModel.currentIndex = pausedIndex;
        } else if (usefulIndex >= 0) {
            mprisModel.currentIndex = usefulIndex;
        } else if (original < n) {
            mprisModel.currentIndex = original;
        } else {
            mprisModel.currentIndex = 0;
        }
    }

    // ---- 控制 ----
    function playPause() {
        if (bridge.hasPlayer && bridge.canControl) {
            bridge.player.PlayPause();
        }
    }

    function next() {
        if (bridge.hasPlayer && bridge.canGoNext) {
            bridge.player.Next();
        }
    }

    function previous() {
        if (bridge.hasPlayer && bridge.canGoPrevious) {
            bridge.player.Previous();
        }
    }

    function raisePlayer() {
        if (bridge.hasPlayer && bridge.canRaise) {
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
    }

    function changeVolume(delta) {
        if (!bridge.hasPlayer) {
            return;
        }
        if (bridge.player.volume > 0.001) {
            bridge._lastVolume = bridge.player.volume;
        }
        bridge.player.changeVolume(delta, true);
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

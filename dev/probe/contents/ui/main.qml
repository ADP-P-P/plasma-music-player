import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: applet
    preferredRepresentation: fullRepresentation

    fullRepresentation: Item {
        id: probeRoot
        width: 660; height: 560
        property string info: "init"
        property string api: "init"

        Mpris.Mpris2Model { id: model }

        Column {
            anchors.fill: parent; anchors.margins: 8; spacing: 4
            Text { text: "PROBE 4"; color: "white"; font.pixelSize: 15 }
            Text { color: "white"; font.pixelSize: 10; width: parent.width; wrapMode: Text.Wrap; text: probeRoot.info }
            Text { color: "#a8e6a1"; font.pixelSize: 10; width: parent.width; wrapMode: Text.Wrap; text: probeRoot.api }
        }

        function themeDump() {
            var out = []
            function attempt(label, fn) { try { out.push(label + "=" + fn()) } catch (e) { out.push(label + " ERR " + e) } }
            attempt("Kirigami.Theme.textColor", function() { return Kirigami.Theme.textColor })
            attempt("Kirigami.Theme.backgroundColor", function() { return Kirigami.Theme.backgroundColor })
            attempt("Kirigami.Theme.highlightColor", function() { return Kirigami.Theme.highlightColor })
            attempt("Kirigami.Theme.highlightedTextColor", function() { return Kirigami.Theme.highlightedTextColor })
            attempt("Kirigami.Theme.colorSet", function() { return Kirigami.Theme.colorSet })
            attempt("Kirigami.Theme.disabledTextColor", function() { return Kirigami.Theme.disabledTextColor })
            attempt("Kirigami.ColorUtils.brightnessForColor(bg)", function() { return Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) })
            attempt("PlasmaCore.Theme.textColor", function() { return PlasmaCore.Theme.textColor })
            attempt("PlasmaCore.Theme.backgroundColor", function() { return PlasmaCore.Theme.backgroundColor })
            attempt("PlasmaCore.Theme.highlightColor", function() { return PlasmaCore.Theme.highlightColor })
            attempt("Plasmoid.formFactor", function() { return applet.Plasmoid.formFactor })
            return out.join("\n")
        }

        function apiDump() {
            var out = []
            var n = model.rowCount()
            var p = null
            for (var i = 0; i < n; i++) {
                model.currentIndex = i
                var pp = model.currentPlayer
                if (pp && pp.playbackStatus === Mpris.PlaybackStatus.Playing) { p = pp; break }
            }
            if (!p) { model.currentIndex = 0; p = model.currentPlayer }
            if (!p) return "NO PLAYER"
            out.push("picked=" + p.identity + " status=" + p.playbackStatus + " title=" + p.track)
            out.push("length(us)=" + p.length + " pos(us)=" + p.position + " rate=" + p.rate)
            out.push("volume=" + p.volume + " loop=" + p.loopStatus + " shuffle=" + p.shuffle)
            out.push("canSeek=" + p.canSeek + " canGoNext=" + p.canGoNext + " canRaise=" + p.canRaise + " iconName=" + p.iconName)

            var v0 = p.volume
            try { p.volume = v0; out.push("volume write same OK, now=" + p.volume) } catch (e) { out.push("volume write ERR " + e) }
            try { p.volume = v0 } catch (e) {}
            var l0 = p.loopStatus
            try { p.loopStatus = l0; out.push("loop write same OK, now=" + p.loopStatus) } catch (e) { out.push("loop write ERR " + e) }
            try { p.loopStatus = l0 } catch (e) {}
            var s0 = p.shuffle
            try { p.shuffle = s0; out.push("shuffle write same OK, now=" + p.shuffle) } catch (e) { out.push("shuffle write ERR " + e) }
            try { p.shuffle = s0 } catch (e) {}
            var pos0 = p.position
            try { p.position = pos0; out.push("position write same OK, now=" + p.position) } catch (e) { out.push("position write ERR " + e) }
            return out.join("\n")
        }

        Timer {
            interval: 2500; running: true; repeat: false
            onTriggered: {
                probeRoot.info = themeDump()
                probeRoot.api = apiDump()
            }
        }
    }
}

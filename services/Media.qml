pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    property var picked: null
    readonly property var player: (picked && players.includes(picked)) ? picked : players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool hasPlayer: player !== null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle || "nothing playing"
    readonly property string artist: player?.trackArtist || player?.identity || ""
    readonly property string art: player?.trackArtUrl ?? ""
    readonly property real length: player?.length ?? 0
    property real position: 0

    function toggle(): void {
        if (player?.canTogglePlaying)
            player.togglePlaying();
    }

    function next(): void {
        if (player?.canGoNext)
            player.next();
    }

    function previous(): void {
        if (player?.canGoPrevious)
            player.previous();
    }

    function stop(): void {
        player?.stop();
    }

    function seek(fraction: real): void {
        if (player?.canSeek && length > 0)
            player.position = fraction * length;
    }

    function cycle(): void {
        if (players.length > 1)
            picked = players[(players.indexOf(player) + 1) % players.length];
    }

    // Mpris only reports position on change, so poll while playing.
    Timer {
        running: root.playing
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.position = root.player?.position ?? 0
    }

    Connections {
        target: root.player
        function onPostTrackChanged() {
            root.position = 0;
        }
    }
}

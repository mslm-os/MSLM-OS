// MSLM OS "Welcome back" overlay. Qt 6.5 or newer (QtQuick.Effects). Offline, no network.
// Run:  qml6 /usr/share/mslm/welcome-back/overlay.qml --text "Welcome back, Sara" --rtl 0 --secs 3 --bg /tmp/desktop.png
// QML cannot read environment variables, so values come as arguments. The launcher script
// (mslm-welcome-back.py) also exports MSLM_WB_TEXT, MSLM_WB_RTL, MSLM_WB_SECS, MSLM_WB_BG and
// turns them into these arguments, so the environment variables are the public interface.
// MSLM design (White and Black themes, star logo): optional --name, --greeting, --theme white|black.
// Without --name it shows --text as before.
// Frameless, full screen, quits by itself after --secs seconds (default 3, 0.5 s fade in and out).
import QtQuick
import QtQuick.Window
import QtQuick.Effects

Window {
    id: win
    property string argText: arg("--text", "Welcome back")
    property string argName: arg("--name", "")
    property string argGreeting: arg("--greeting", argName !== "" ? argText.replace(argName, "").trim() : argText)
    property bool argRtl: arg("--rtl", "0") === "1"
    property int argSecs: Math.max(1, Math.min(10, parseInt(arg("--secs", "3")) || 3))
    property string argBg: arg("--bg", "")
    property bool light: arg("--theme", "black") === "white"
    readonly property color fg: light ? "#1E1E1E" : "#F2F2F2"
    readonly property color textOnFg: light ? "#FFFFFF" : "#050505"

    function arg(name, def) {
        var a = Qt.application.arguments
        for (var i = 0; i < a.length - 1; i++)
            if (a[i] === name) return a[i + 1]
        return def
    }

    visible: true
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    color: "transparent"
    title: "MSLM Welcome back"

    Item {
        id: root
        anchors.fill: parent
        opacity: 0
        LayoutMirroring.enabled: win.argRtl
        LayoutMirroring.childrenInherit: true

        Rectangle { anchors.fill: parent; color: shot.status === Image.Ready ? (win.light ? "#F7F7F7" : "#050505") : "#00000000" } // opaque base under the blur
        // 1. Blur of a screenshot of the desktop (works on any compositor).
        Image {
            id: shot
            anchors.fill: parent
            source: win.argBg !== "" ? "file://" + win.argBg : ""
            fillMode: Image.PreserveAspectCrop
            visible: false
            asynchronous: false
        }
        MultiEffect {
            anchors.fill: parent
            source: shot
            visible: shot.status === Image.Ready
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            brightness: win.light ? 0.05 : -0.12
        }
        // 2. Veil (35% black or white). Without a screenshot it is more opaque so the text stays readable.
        Rectangle {
            anchors.fill: parent
            color: shot.status === Image.Ready ? (win.light ? "#59FFFFFF" : "#59000000")
                                               : (win.light ? "#F2F7F7F7" : "#F2050505")
        }

        Column {
            anchors.centerIn: parent
            width: parent.width * 0.88
            spacing: 0
            // Final MSLM star logo, 84 px (white or black file in this folder)
            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 84; height: 84
                sourceSize: Qt.size(168, 168)
                source: Qt.resolvedUrl(win.light ? "mslm-logo-white.svg" : "mslm-logo-black.svg")
            }
            Item { width: 1; height: 22 }
            Rectangle { // avatar with the first letter of the name
                visible: win.argName !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                width: 104; height: 104; radius: 52
                color: win.fg
                Text {
                    anchors.centerIn: parent
                    text: win.argName.length > 0 ? win.argName.charAt(0).toUpperCase() : ""
                    color: win.textOnFg
                    font.pixelSize: 46
                }
            }
            Item { width: 1; height: 22; visible: win.argName !== "" }
            Text {
                width: parent.width
                text: win.argGreeting
                color: win.fg
                font.pixelSize: Math.max(30, Math.min(parent.width, win.height * 1.6) / 30)
                font.weight: Font.Light
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 1.25
            }
            Text {
                visible: win.argName !== ""
                width: parent.width
                text: win.argName
                color: win.fg
                font.pixelSize: Math.max(36, Math.min(parent.width, win.height * 1.6) / 24)
                font.bold: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 1.25
            }
            Item { width: 1; height: 28 }
            Rectangle { // thin progress bar, fills over the time on screen
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(220, win.width * 0.4); height: 3; radius: 2
                color: win.light ? "#33000000" : "#33FFFFFF"
                clip: true
                Rectangle {
                    id: fill
                    height: parent.height; radius: 2; color: win.fg
                    // progress 0..1 animates; width follows the bar width (it is not known at start-up)
                    property real p: 0
                    width: parent.width * p
                    NumberAnimation on p { from: 0; to: 1; duration: win.argSecs * 1000; running: true }
                }
            }
        }

        SequentialAnimation on opacity {
            running: true
            NumberAnimation { to: 1; duration: 500; easing.type: Easing.OutQuad }
            PauseAnimation { duration: Math.max(0, win.argSecs * 1000 - 1000) }
            NumberAnimation { to: 0; duration: 500; easing.type: Easing.InQuad }
            ScriptAction { script: Qt.quit() }
        }
    }
    // Safety: never stay on screen longer than the time plus one second.
    Timer { interval: win.argSecs * 1000 + 1000; running: true; onTriggered: Qt.quit() }
    // Any key or click closes it early.
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
}

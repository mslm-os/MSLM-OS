/* MSLM OS installer slideshow (Calamares slideshow API 2). One calm slide. */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    Timer { interval: 20000; running: true; repeat: true; onTriggered: presentation.goToNextSlide() }
    Slide {
        Rectangle { anchors.fill: parent; color: "#F7F7F7" }
        Image { id: logo; source: "logo.png"; width: 96; height: 96; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.25 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; anchors.top: logo.bottom; anchors.topMargin: 24
            text: "MSLM OS"; color: "#1E1E1E"; font.pixelSize: 34; font.weight: Font.Light; font.letterSpacing: 6
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 60
            text: qsTr("Installing MSLM OS. This takes a few minutes."); color: "#1E1E1E"; font.pixelSize: 15; opacity: 0.8
        }
    }
}

// SDDM login screen, made to match hypr/hyprlock.conf.
// Preview without logging out:  sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hypr-lock
import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "black"

    readonly property color teal: "#1ae5cc"
    readonly property string fontName: config.font

    // Log in as the last user (or the one install.sh set), into plain Hyprland
    property string userName: userModel.lastUser !== "" ? userModel.lastUser : config.defaultUser
    property int sessionIndex: sessionModel.lastIndex
    property bool checking: false
    property bool failed: false

    function clockText() {
        var d = new Date()
        var h = d.getHours() % 12 || 12
        var m = d.getMinutes()
        return h + ":" + (m < 10 ? "0" + m : m)
    }

    Repeater {
        model: sessionModel
        delegate: Item {
            Component.onCompleted: if (model.file === config.sessionFile) root.sessionIndex = index
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.checking = false
            root.failed = true
            password.text = ""
            password.forceActiveFocus()
            failTimer.restart()
        }
    }
    Timer { id: failTimer; interval: 2500; onTriggered: root.failed = false }

    // Background: the same wallpaper as the lock screen, pre-blurred and dimmed
    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }

    // Clock
    Text {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -140
        color: "#eeffffff"
        font.family: root.fontName
        font.pointSize: 96
        text: root.clockText()
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#aa000000"
            shadowBlur: 1.0
            blurMax: 32
            autoPaddingEnabled: true
            shadowVerticalOffset: 2
            shadowHorizontalOffset: 0
        }
    }

    // Date
    Text {
        id: date
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -60
        color: "#99ffffff"
        font.family: root.fontName
        font.pointSize: 14
        text: Qt.formatDate(new Date(), "dddd d MMMM")
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            clock.text = root.clockText()
            date.text = Qt.formatDate(new Date(), "dddd d MMMM")
        }
    }

    // Password box: teal = ready, white = checking, red = wrong, amber = Caps Lock
    TextField {
        id: password
        width: 300
        height: 48
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 40
        echoMode: TextInput.Password
        passwordCharacter: "•"
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        color: "white"
        font.family: root.fontName
        font.pointSize: 14
        placeholderText: "Password"
        placeholderTextColor: "#888888"
        readOnly: root.checking
        focus: true

        background: Rectangle {
            radius: height / 2
            color: "#aa000000"
            border.width: 2
            border.color: root.failed ? "#ff5f7e"
                        : root.checking ? "#ffffff"
                        : keyboard.capsLock ? "#f5c26b"
                        : root.teal
            Behavior on border.color { ColorAnimation { duration: 250 } }
        }

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#99000000"
            shadowBlur: 0.8
            shadowVerticalOffset: 4
            shadowHorizontalOffset: 0
        }

        onAccepted: {
            if (text === "" || root.checking) return
            root.failed = false
            root.checking = true
            sddm.login(root.userName, text, root.sessionIndex)
        }
        Component.onCompleted: forceActiveFocus()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: password.bottom
        anchors.topMargin: 14
        text: "Wrong password"
        color: "#ff5f7e"
        font.family: root.fontName
        font.pointSize: 11
        opacity: root.failed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // Restart / Shut down, bottom right: faint until hovered
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 24

        Text {
            text: "Restart"
            color: rebootArea.containsMouse ? "white" : "#88ffffff"
            font.family: root.fontName
            font.pointSize: 11
            Behavior on color { ColorAnimation { duration: 150 } }
            MouseArea {
                id: rebootArea
                anchors.fill: parent
                anchors.margins: -8
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        Text {
            text: "Shut down"
            color: powerArea.containsMouse ? "white" : "#88ffffff"
            font.family: root.fontName
            font.pointSize: 11
            Behavior on color { ColorAnimation { duration: 150 } }
            MouseArea {
                id: powerArea
                anchors.fill: parent
                anchors.margins: -8
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }
}

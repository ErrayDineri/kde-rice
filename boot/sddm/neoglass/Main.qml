// NeoGlass SDDM theme — minimal, Samurai wallpaper colors. No avatar, no card, no blur (fast).
import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0d1019"

    readonly property color text: "#f2eef6"
    readonly property color dim: "#a49cb8"
    readonly property color faint: "#7d7590"
    readonly property color accent: "#e0468a"
    readonly property string fontFamily: config.font || "Noto Sans"
    // scale with screen height so it looks the same at 1080p and 1600p
    readonly property real s: Math.max(0.8, height / 1080)

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string userName: userModel.lastUser !== "" ? userModel.lastUser
                              : (userModel.count > 0 ? userModel.data(userModel.index(0, 0), Qt.UserRole + 1) : "")

    property string userIcon: ""

    function refreshUser() {
        if (userModel.count === 0) return
        userIcon = userModel.data(userModel.index(userIndex, 0), Qt.UserRole + 4) || ""   // IconRole
        userName = userModel.data(userModel.index(userIndex, 0), Qt.UserRole + 1) || userName
    }
    Component.onCompleted: { refreshUser(); password.forceActiveFocus() }

    Image {
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // ---------- clock ----------
    Column {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: form.top
        anchors.bottomMargin: 64 * root.s
        spacing: 6 * root.s
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: clock.now = new Date() }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.now, "HH:mm")
            color: root.text
            font { pixelSize: 96 * root.s; weight: Font.Light; family: root.fontFamily; letterSpacing: -2 * root.s }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.now, "dddd d MMMM")
            color: root.dim
            font { pixelSize: 17 * root.s; family: root.fontFamily }
        }
    }

    // ---------- user + password ----------
    Column {
        id: form
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 40 * root.s
        spacing: 14 * root.s

        // round account picture; hidden entirely when the account has none
        Item {
            width: 96 * root.s; height: width
            anchors.horizontalCenter: parent.horizontalCenter
            visible: avatarImg.status === Image.Ready
            Image {   // pictures are stored round (transparent corners), so no shader mask is needed
                id: avatarImg
                anchors.fill: parent
                source: root.userIcon === "" ? "" : (root.userIcon.startsWith("/") ? "file://" + root.userIcon : root.userIcon)
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
            }
            Rectangle {   // hairline ring
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.18)
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.userName
            color: root.text
            font { pixelSize: 18 * root.s; family: root.fontFamily }
            MouseArea {   // several accounts: click the name to switch
                anchors.fill: parent
                enabled: userModel.count > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: { root.userIndex = (root.userIndex + 1) % userModel.count; root.refreshUser() }
            }
        }

        Row {
            id: field
            spacing: 8 * root.s
            TextField {
                id: password
                width: 280 * root.s
                height: 44 * root.s
                echoMode: TextInput.Password
                placeholderText: "Password"
                placeholderTextColor: root.faint
                color: root.text
                font { pixelSize: 16 * root.s; family: root.fontFamily }
                leftPadding: 20 * root.s
                focus: true
                background: Rectangle {
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: password.activeFocus ? Qt.rgba(0.878, 0.275, 0.541, 0.7) : Qt.rgba(1, 1, 1, 0.10)
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
            }
            Button {
                id: go
                width: 44 * root.s; height: 44 * root.s
                onClicked: root.doLogin()
                contentItem: Text {
                    text: "›"
                    color: "#ffffff"
                    font { pixelSize: 26 * root.s; family: root.fontFamily }
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    bottomPadding: 3 * root.s
                }
                background: Rectangle {
                    radius: height / 2
                    color: go.down ? "#b8306b" : (go.hovered ? "#ec66a2" : root.accent)
                }
            }
        }

        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            height: 18 * root.s
            color: root.accent
            text: keyboard.capsLock ? "Caps Lock is on" : ""
            font { pixelSize: 14 * root.s; family: root.fontFamily }
        }

        SequentialAnimation {
            id: shake
            NumberAnimation { target: field; property: "x"; to: -12; duration: 50 }
            NumberAnimation { target: field; property: "x"; to: 12; duration: 70 }
            NumberAnimation { target: field; property: "x"; to: -6; duration: 60 }
            NumberAnimation { target: field; property: "x"; to: 0; duration: 50 }
        }
    }

    function doLogin() {
        message.text = ""
        sddm.login(root.userName, password.text, root.sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            message.text = "Wrong password"
            shake.start()
            password.forceActiveFocus()
        }
    }

    // ---------- bottom: quiet text links ----------
    component Link: Text {
        id: l
        property bool active: true
        signal clicked()
        color: !active ? root.faint : (ma.containsMouse ? root.text : root.dim)
        font { pixelSize: 14 * root.s; family: root.fontFamily }
        Behavior on color { ColorAnimation { duration: 120 } }
        MouseArea {
            id: ma
            anchors.fill: parent
            anchors.margins: -6 * root.s
            hoverEnabled: true
            enabled: l.active
            cursorShape: Qt.PointingHandCursor
            onClicked: l.clicked()
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 32 * root.s
        spacing: 28 * root.s
        Link {
            text: (sessionModel.data(sessionModel.index(root.sessionIndex, 0), Qt.UserRole + 4) || "Plasma")
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % Math.max(1, sessionModel.rowCount())
        }
        Text { text: "·"; color: root.faint; font.pixelSize: 14 * root.s }
        Link { text: "sleep";     active: sddm.canSuspend;  onClicked: sddm.suspend() }
        Link { text: "restart";   active: sddm.canReboot;   onClicked: sddm.reboot() }
        Link { text: "shut down"; active: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }
}

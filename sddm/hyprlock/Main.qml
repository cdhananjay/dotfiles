import QtQuick
import QtQuick.Effects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#12161a" // rgb(18, 22, 26) fallback from hyprlock.conf

    LayoutMirroring.enabled: Qt.locale().textDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    readonly property string fontFamily: config.font || "Adwaita Sans"
    readonly property color fgColor: "#f4f4f5"
    readonly property color fgMuted: Qt.rgba(244 / 255, 244 / 255, 245 / 255, 0.78)
    readonly property color glassFill: Qt.rgba(1, 1, 1, 0.14)
    readonly property color glassBorder: Qt.rgba(1, 1, 1, 0.28)
    readonly property color checkColor: Qt.rgba(125 / 255, 211 / 255, 252 / 255, 0.85)
    readonly property color failColor: Qt.rgba(248 / 255, 113 / 255, 113 / 255, 0.85)
    readonly property color capsColor: Qt.rgba(253 / 255, 224 / 255, 71 / 255, 0.85)

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property bool checking: false
    property bool failed: false
    property int failCount: 0
    property date now: new Date()

    readonly property string currentUser: (userView.currentItem && userView.currentItem.userName)
                                          ? userView.currentItem.userName
                                          : userModel.lastUser
    readonly property string currentSession: (sessionView.currentItem && sessionView.currentItem.sessionName)
                                             ? sessionView.currentItem.sessionName
                                             : "Session"

    function attemptLogin() {
        if (checking || currentUser.length === 0)
            return
        checking = true
        failed = false
        sddm.login(currentUser, passwordInput.text, sessionIndex)
    }

    function cycleUser() {
        if (userView.count > 1)
            userIndex = (userIndex + 1) % userView.count
    }

    function cycleSession() {
        if (sessionView.count > 1)
            sessionIndex = (sessionIndex + 1) % sessionView.count
    }

    TextConstants { id: textConstants }

    // Hidden ListViews to read model.name cleanly without hardcoded role IDs
    ListView {
        id: userView
        visible: false
        model: userModel
        currentIndex: root.userIndex
        delegate: Item {
            required property string name
            readonly property string userName: name
        }
    }

    ListView {
        id: sessionView
        visible: false
        model: sessionModel
        currentIndex: root.sessionIndex
        delegate: Item {
            required property string name
            readonly property string sessionName: name
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            root.checking = false
            root.failed = false
        }

        function onLoginFailed() {
            root.checking = false
            root.failed = true
            root.failCount += 1
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }

    // Blurred & darkened wallpaper matching hyprlock.conf
    Image {
        id: bgImage
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: bgImage
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: 48
        brightness: -0.28
        contrast: -0.05
        saturation: 0.17
        visible: bgImage.status === Image.Ready
    }

    // Main content container (fade-in on load)
    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 350
            easing.type: Easing.OutQuint
            running: true
        }

        // Clock (hyprlock: position = 0, 85 -> 85px above center)
        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -85
            text: Qt.formatDateTime(root.now, "h:mm AP")
            color: root.fgColor
            font.family: root.fontFamily
            font.pixelSize: 76
            visible: false
        }

        MultiEffect {
            anchors.fill: clockText
            source: clockText
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.18)
            shadowBlur: 0.35
            shadowVerticalOffset: 2
        }

        // Date (hyprlock: position = 0, 18 -> 18px above center)
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -18
            text: Qt.formatDateTime(root.now, "dddd, MMMM dd")
            color: root.fgMuted
            font.family: root.fontFamily
            font.pixelSize: 18
            visible: false
        }

        MultiEffect {
            anchors.fill: dateText
            source: dateText
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.32)
            shadowBlur: 0.35
            shadowVerticalOffset: 2
        }

        // Shadow behind the floating frosted-glass password pill
        Rectangle {
            id: pillShadowSource
            anchors.centerIn: passwordPill
            width: passwordPill.width
            height: passwordPill.height
            radius: passwordPill.radius
            color: Qt.rgba(0, 0, 0, 0.28)
            visible: false
        }

        MultiEffect {
            anchors.fill: pillShadowSource
            source: pillShadowSource
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.28)
            shadowBlur: 0.6
            shadowVerticalOffset: 3
        }

        // Floating frosted-glass password pill (hyprlock: 260x46, position = 0, -65)
        Rectangle {
            id: passwordPill
            width: 260
            height: 46
            radius: height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 65
            color: root.glassFill
            border.width: 1
            border.color: {
                if (root.checking)
                    return root.checkColor
                if (root.failed && passwordInput.text.length === 0)
                    return root.failColor
                if (keyboard.capsLock)
                    return root.capsColor
                return root.glassBorder
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                id: placeholderLabel
                anchors.centerIn: parent
                text: (root.failed && passwordInput.text.length === 0)
                      ? "Wrong password (" + root.failCount + ")"
                      : "Enter password"
                color: (root.failed && passwordInput.text.length === 0)
                       ? Qt.rgba(244 / 255, 244 / 255, 245 / 255, 0.85)
                       : Qt.rgba(244 / 255, 244 / 255, 245 / 255, 0.65)
                font.family: root.fontFamily
                font.pixelSize: 15
                visible: passwordInput.text.length === 0
            }

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.fgColor
                selectionColor: Qt.rgba(125 / 255, 211 / 255, 252 / 255, 0.35)
                font.family: root.fontFamily
                font.pixelSize: 14
                font.letterSpacing: 3
                cursorVisible: false
                focus: true

                onTextChanged: {
                    if (text.length > 0 && root.failed)
                        root.failed = false
                }

                Keys.onReturnPressed: root.attemptLogin()
                Keys.onEnterPressed: root.attemptLogin()
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                onClicked: passwordInput.forceActiveFocus()
            }
        }

        // Minimal, unobtrusive bottom bar for user, session & power controls
        Row {
            id: bottomBar
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            opacity: barHover.containsMouse ? 0.95 : 0.55

            Behavior on opacity {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            HoverHandler {
                id: barHover
            }

            // User selector pill
            Rectangle {
                height: 28
                width: userLabel.implicitWidth + 24
                radius: height / 2
                color: userMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : root.glassFill
                border.width: 1
                border.color: root.glassBorder

                Text {
                    id: userLabel
                    anchors.centerIn: parent
                    text: root.currentUser
                    color: root.fgMuted
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: userMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: userView.count > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.cycleUser()
                        passwordInput.forceActiveFocus()
                    }
                }
            }

            // Session selector pill
            Rectangle {
                height: 28
                width: sessionLabel.implicitWidth + 24
                radius: height / 2
                color: sessionMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : root.glassFill
                border.width: 1
                border.color: root.glassBorder

                Text {
                    id: sessionLabel
                    anchors.centerIn: parent
                    text: root.currentSession
                    color: root.fgMuted
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: sessionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: sessionView.count > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.cycleSession()
                        passwordInput.forceActiveFocus()
                    }
                }
            }

            // Suspend button
            Rectangle {
                visible: sddm.canSuspend
                height: 28
                width: suspendLabel.implicitWidth + 20
                radius: height / 2
                color: suspendMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : root.glassFill
                border.width: 1
                border.color: root.glassBorder

                Text {
                    id: suspendLabel
                    anchors.centerIn: parent
                    text: "Suspend"
                    color: root.fgMuted
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: suspendMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.suspend()
                }
            }

            // Reboot button
            Rectangle {
                visible: sddm.canReboot
                height: 28
                width: rebootLabel.implicitWidth + 20
                radius: height / 2
                color: rebootMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : root.glassFill
                border.width: 1
                border.color: root.glassBorder

                Text {
                    id: rebootLabel
                    anchors.centerIn: parent
                    text: "Reboot"
                    color: root.fgMuted
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            // Power off button
            Rectangle {
                visible: sddm.canPowerOff
                height: 28
                width: powerLabel.implicitWidth + 20
                radius: height / 2
                color: powerMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : root.glassFill
                border.width: 1
                border.color: root.glassBorder

                Text {
                    id: powerLabel
                    anchors.centerIn: parent
                    text: "Power Off"
                    color: root.fgMuted
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    Component.onCompleted: passwordInput.forceActiveFocus()
}

import QtQuick
import Qt5Compat.GraphicalEffects
import QtQuick.Controls
import SddmComponents

Item {
    id: loginScreen
    signal close
    signal toggleLayoutPopup

    state: "normal"
    property bool stateChanging: false
    readonly property bool isSelectingUser: state === "selectingUser"

    function safeStateChange(newState) {
        if (!stateChanging) {
            stateChanging = true;
            state = newState;
            stateChanging = false;
        }
    }

    onStateChanged: {
        if (state === "normal")
            resetFocus();
    }

    readonly property alias password: password
    readonly property alias loginButton: loginButton
    readonly property alias loginContainer: loginContainer
    readonly property alias loginLayout: formColumn
    // The backdrop, blurred behind the frosted card.
    property Item blurSource

    property bool showKeyboard: !Config.virtualKeyboardStartHidden
    property bool foundUsers: userModel.count > 0

    property int sessionIndex: 0
    property int userIndex: 0
    property string userName: ""
    property string userRealName: ""
    property string userIcon: ""
    property bool userNeedsPassword: true

    // Access card on the right.
    readonly property real margin: Math.max(48, width * 0.05)
    readonly property real cardWidth: 400
    // Logo is a 400x200 item whose 200px mark scales to 0.36 (72px).
    // Corner logo: the 400×200 logo item scales about its centre, and its mark
    // starts 90 px left of and 88 px above that centre at full size. Place the
    // mark's top-left at (margin, 38).
    readonly property real logoScale: 0.6
    readonly property real logoTargetX: margin - 200 + 90 * logoScale
    readonly property real logoTargetY: 38 - 100 + 88 * logoScale

    function login() {
        var user = foundUsers ? userName : userInput.text;
        if (user && user !== "") {
            sddm.login(user, password.text, sessionIndex);
        } else {
            loginMessage.warn(textConstants.promptUser || "Enter your user!", "error");
        }
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            loginContainer.scale = 0.0;
        }

        function onLoginFailed() {
            loginMessage.warn(textConstants.loginFailed || "Login failed", "error");
            password.text = "";
        }

        function onInformationMessage(message) {
            loginMessage.warn(message, "error");
        }
    }

    function updateCapsLock() {
        if (root.capsLockOn) {
            loginMessage.warn(textConstants.capslockWarning || "Caps Lock is on", "warning");
        } else {
            loginMessage.clear();
        }
    }

    function resetFocus() {
        if (!loginScreen.foundUsers) {
            userInput.input.forceActiveFocus();
        } else if (loginScreen.userNeedsPassword) {
            password.input.forceActiveFocus();
        } else {
            loginButton.forceActiveFocus();
        }
    }

    Item {
        id: loginShell
        anchors.fill: parent

        // Kristen Wright's last line, bottom left.
        Text {
            x: loginScreen.margin
            y: loginScreen.height - 30 - height
            text: "Well then, goodnight, Terra. Good night, universe."
            font.family: "IBM Plex Sans"
            font.italic: true
            font.pixelSize: 17
            color: "#1b2030"
        }

        // Access card on a topographic sheet.
        Rectangle {
            id: loginContainer
            x: loginScreen.width - loginScreen.margin - loginScreen.cardWidth
            y: (loginScreen.height - height) / 2 - 20
            width: loginScreen.cardWidth
            height: formColumn.y + formColumn.height + 40
            color: "transparent"
            radius: 20
            scale: 0.96

            Behavior on scale {
                enabled: Config.enableAnimations
                NumberAnimation {
                    duration: 220
                }
            }

            // Frosted glass with faint contour lines.
            Glass {
                anchors.fill: parent
                source: loginScreen.blurSource
                radius: loginContainer.radius
            }
            Image {
                anchors.fill: parent
                source: "../art/topo.png"
                fillMode: Image.PreserveAspectCrop
                smooth: true
                opacity: 0.55
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: loginContainer.width
                        height: loginContainer.height
                        radius: loginContainer.radius
                    }
                }
            }

            Column {
                id: formColumn
                x: 28
                y: 52
                width: parent.width - 56
                spacing: 22

                Item {
                    width: parent.width
                    height: userSelector.height
                    visible: loginScreen.foundUsers

                    UserSelector {
                        id: userSelector
                        visible: loginScreen.foundUsers
                        width: Config.avatarActiveSize * Config.generalScale
                        height: Config.avatarActiveSize * Config.generalScale
                        anchors.left: parent.left
                        anchors.top: parent.top
                        listUsers: loginScreen.isSelectingUser
                        enabled: true
                        orientation: "horizontal"
                        activeFocusOnTab: true

                        onOpenUserList: {
                            safeStateChange("selectingUser");
                        }

                        onCloseUserList: {
                            safeStateChange("normal");
                            loginScreen.resetFocus();
                        }

                        onUserChanged: function(index, name, realName, icon, needsPassword) {
                            if (loginScreen.foundUsers) {
                                loginScreen.userIndex = index;
                                loginScreen.userName = name;
                                loginScreen.userRealName = realName;
                                loginScreen.userIcon = icon;
                                loginScreen.userNeedsPassword = needsPassword;
                            }
                        }
                    }

                    Column {
                        anchors.left: userSelector.right
                        anchors.leftMargin: 24
                        anchors.right: parent.right
                        anchors.verticalCenter: userSelector.verticalCenter
                        spacing: 6
                        opacity: loginScreen.isSelectingUser ? 0 : 1

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: loginScreen.userRealName || loginScreen.userName || ""
                            font.family: Config.usernameFontFamily
                            font.weight: Config.usernameFontWeight
                            font.pixelSize: Config.usernameFontSize * Config.generalScale
                            font.letterSpacing: -1
                            color: Config.usernameColor
                        }

                    }
                }

                Input {
                    id: userInput
                    visible: !loginScreen.foundUsers
                    width: parent.width
                    icon: Config.getIcon("user-default")
                    placeholder: (textConstants && textConstants.userName) ? textConstants.userName : "Username"
                    isPassword: false
                    splitBorderRadius: false
                    enabled: true

                    onAccepted: {
                        loginScreen.login();
                    }
                }

                Item {
                    id: passwordRow
                    width: parent.width
                    height: Math.max(password.height, loginButton.height)

                    Input {
                        id: password
                        width: parent.width - (loginButton.visible ? loginButton.width + Config.loginButtonMarginLeft : 0)
                        enabled: loginScreen.state === "normal"
                        visible: loginScreen.userNeedsPassword || !loginScreen.foundUsers
                        icon: Config.getIcon(Config.passwordInputIcon)
                        placeholder: (textConstants && textConstants.password) ? textConstants.password : "Password"
                        isPassword: true
                        splitBorderRadius: false
                        anchors.left: parent.left

                        onAccepted: {
                            loginScreen.login();
                        }
                    }

                    IconButton {
                        id: loginButton
                        visible: !Config.loginButtonHideIfNotNeeded || !loginScreen.userNeedsPassword
                        enabled: loginScreen.state !== "selectingUser"
                        activeFocusOnTab: true
                        icon: Config.getIcon(Config.loginButtonIcon)
                        label: textConstants.login ? textConstants.login : "Login"
                        showLabel: Config.loginButtonShowTextIfNoPassword && !loginScreen.userNeedsPassword
                        tooltipText: !Config.tooltipsDisableLoginButton && (!Config.loginButtonShowTextIfNoPassword || loginScreen.userNeedsPassword) ? (textConstants.login || "Login") : ""
                        iconSize: Config.loginButtonIconSize
                        fontFamily: Config.loginButtonFontFamily
                        fontSize: Config.loginButtonFontSize
                        fontWeight: Config.loginButtonFontWeight
                        contentColor: Config.loginButtonContentColor
                        activeContentColor: Config.loginButtonActiveContentColor
                        backgroundColor: Config.loginButtonBackgroundColor
                        backgroundOpacity: Config.loginButtonBackgroundOpacity
                        activeBackgroundColor: Config.loginButtonActiveBackgroundColor
                        activeBackgroundOpacity: Config.loginButtonActiveBackgroundOpacity
                        borderSize: Config.loginButtonBorderSize
                        borderColor: Config.loginButtonBorderColor
                        borderRadiusLeft: Config.loginButtonBorderRadiusLeft
                        borderRadiusRight: Config.loginButtonBorderRadiusRight
                        height: Config.passwordInputHeight * Config.generalScale
                        anchors.right: parent.right

                        onClicked: {
                            loginScreen.login();
                        }
                    }
                }

                Text {
                    id: loginMessage
                    property bool capslockWarning: false
                    width: parent.width
                    visible: text !== "" && (capslockWarning ? loginScreen.userNeedsPassword : true)
                    opacity: visible ? 1.0 : 0.0
                    wrapMode: Text.Wrap
                    font.pixelSize: Config.warningMessageFontSize * Config.generalScale
                    font.family: Config.warningMessageFontFamily
                    font.weight: Config.warningMessageFontWeight
                    color: Config.warningMessageNormalColor

                    Behavior on opacity {
                        enabled: Config.enableAnimations
                        NumberAnimation {
                            duration: 150
                        }
                    }

                    function warn(message, type) {
                        clear();
                        text = message;
                        color = type === "error" ? Config.warningMessageErrorColor : (type === "warning" ? Config.warningMessageWarningColor : Config.warningMessageNormalColor);
                        if (message === (textConstants.capslockWarning || "Caps Lock is on"))
                            capslockWarning = true;
                    }

                    function clear() {
                        text = "";
                        capslockWarning = false;
                    }

                    Component.onCompleted: {
                        if (root.capsLockOn)
                            loginMessage.warn(textConstants.capslockWarning || "Caps Lock is on", "warning");
                    }
                }
            }

        }

        Item {
            id: footerRow
            anchors {
                right: parent.right
                bottom: parent.bottom
                rightMargin: loginScreen.margin
                bottomMargin: 30
            }
            width: 460 * Config.generalScale
            height: Config.menuAreaButtonsSize * Config.generalScale

            MenuArea {
                anchors.fill: parent
            }
        }
    }

    CVKeyboard {}

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
            if (Config.lockScreenDisplay)
                loginScreen.close();
            password.text = "";
        } else if (event.key === Qt.Key_CapsLock) {
            root.capsLockOn = !root.capsLockOn;
        }
        event.accepted = true;
    }

    MouseArea {
        id: closeUserSelectorMouseArea
        z: -1
        anchors.fill: parent
        hoverEnabled: true

        onClicked: {
            if (loginScreen.state === "selectingUser")
                safeStateChange("normal");
        }

        onWheel: function(event) {
            if (loginScreen.state === "selectingUser") {
                if (event.angleDelta.y < 0)
                    userSelector.nextUser();
                else
                    userSelector.prevUser();
            }
        }
    }
}

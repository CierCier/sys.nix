import "."
import QtQuick
import SddmComponents
import "components"

Item {
    id: root
    state: Config.lockScreenDisplay ? "lockState" : "loginState"

    // TODO: Add own translations: https://github.com/sddm/sddm/wiki/Localization
    TextConstants {
        id: textConstants
    }

    // Bundled so the theme works without system fonts.
    FontLoader { source: "fonts/BodoniModa-Regular.ttf" }
    FontLoader { source: "fonts/BodoniModa-Italic.ttf" }
    FontLoader { source: "fonts/BodoniModa-SemiBold.ttf" }

    property bool capsLockOn: false
    Component.onCompleted: {
        if (keyboard)
            capsLockOn = keyboard.capsLock;
    }
    onCapsLockOnChanged: {
        loginScreen.updateCapsLock();
    }

    states: [
        State {
            name: "lockState"
            PropertyChanges {
                target: lockScreen
                opacity: 1.0
            }
            PropertyChanges {
                target: loginScreen
                opacity: 0.0
            }
            PropertyChanges {
                target: loginScreen.loginContainer
                scale: 0.96
            }
        },
        State {
            name: "loginState"
            PropertyChanges {
                target: lockScreen
                opacity: 0.0
            }
            PropertyChanges {
                target: loginScreen
                opacity: 1.0
            }
            PropertyChanges {
                target: loginScreen.loginContainer
                scale: 1.0
            }
        }
    ]
    transitions: Transition {
        enabled: Config.enableAnimations
        PropertyAnimation {
            duration: 900
            properties: "opacity"
            easing.type: Easing.OutExpo
        }
        PropertyAnimation {
            duration: 700
            properties: "scale"
            easing.type: Easing.OutExpo
        }
    }

    Item {
        id: mainFrame
        property variant geometry: screenModel.geometry(screenModel.primary)
        x: geometry.x
        y: geometry.y
        width: geometry.width
        height: geometry.height

        Backdrop {
            id: backdrop
            anchors.fill: parent
            animate: Config.enableAnimations
            loud: root.state === "lockState" ? 1.0 : 0.0
        }

        Item {
            id: screenContainer
            anchors.fill: parent
            anchors.top: parent.top

            LockScreen {
                id: lockScreen
                z: root.state === "lockState" ? 2 : 1 // Fix tooltips from the login screen showing up on top of the lock screen.
                anchors.fill: parent
                focus: root.state === "lockState"
                enabled: root.state === "lockState"
                onLoginRequested: {
                    root.state = "loginState";
                    loginScreen.resetFocus();
                }
            }
            LoginScreen {
                id: loginScreen
                blurSource: backdrop
                z: root.state === "loginState" ? 2 : 1
                anchors.fill: parent
                enabled: root.state === "loginState"
                opacity: 0.0
                onClose: {
                    root.state = "lockState";
                }
            }
        }

        RhineLabLogo {
            id: rhineLabLogo
            z: 10
            isIdle: root.state === "lockState"
            scale: isIdle ? 1.0 : loginScreen.logoScale
            x: isIdle ? (mainFrame.width - width) / 2 : loginScreen.logoTargetX
            y: isIdle ? (mainFrame.height - height) / 2 - 40 : loginScreen.logoTargetY

            Behavior on scale {
                enabled: Config.enableAnimations
                NumberAnimation {
                    duration: 800
                    easing.type: Easing.OutExpo
                }
            }
        }
    }
}

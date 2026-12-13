// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Dialogs
import QtQuick.Shapes
import app.nectarlink

// The installer's and the uninstaller's window (src/setup.rs). One window,
// three moments: welcome, working, done. Its own fixed colors (honey on warm
// paper, or on charcoal), following the system's light or dark mode.
NativeWindow {
    id: window
    // Right-to-left languages (Arabic) mirror the whole window.
    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    readonly property bool dark: Setup.dark
    readonly property bool removing: Setup.mode === "remove"
    readonly property bool windowShown: window.visible
        && window.visibility !== Window.Hidden
        && window.visibility !== Window.Minimized
    readonly property bool animate: !Setup.reduceMotion
    readonly property string phase: Setup.phase

    readonly property color bg: dark ? "#09090B" : "#F8FAFC"
    readonly property color ink: dark ? "#F4F4F5" : "#0F172A"
    readonly property color muted: dark ? "#A1A1AA" : "#475569"
    readonly property color honey: dark ? "#38BDF8" : "#0284C7"
    readonly property color onHoney: dark ? "#09090B" : "#FFFFFF"
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0.06, 0.09, 0.16, 0.08)
    readonly property color danger: dark ? "#F87171" : "#DC2626"
    readonly property color panel: dark ? "#111113" : "#FFFFFF"
    readonly property color comb: dark ? Qt.rgba(0.22, 0.74, 0.97, 0.16) : Qt.rgba(0.01, 0.52, 0.78, 0.10)
    readonly property color combGlow: dark ? Qt.rgba(0.22, 0.74, 0.97, 0.45) : Qt.rgba(0.01, 0.52, 0.78, 0.35)

    // Not Theme's: Theme reads the app's settings and data, which setup and
    // the uninstaller (which deletes them) must leave alone.
    readonly property string captionIconFont: Qt.fontFamilies().indexOf("Segoe Fluent Icons") >= 0
        ? "Segoe Fluent Icons" : "Segoe MDL2 Assets"

    readonly property string action: removing ? "remove"
        : Setup.kind === "update" ? "update"
        : Setup.kind === "reinstall" ? "reinstall"
        : "install"

    width: 600
    height: 480
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    visible: true
    title: removing ? qsTr("Desinstalar o Cloud Link") : qsTr("Instalador do Cloud Link")
    color: bg
    backdrop: false
    darkFrame: dark
    captionHeight: 48

    // Closing is ignored while setup works; otherwise it ends the program.
    onCloseRequested: {
        if (window.phase === "working")
            return
        Setup.finish()
        Qt.quit()
    }

    FolderDialog {
        id: dirPicker
        title: qsTr("Instalar o Cloud Link em")
        onAccepted: Setup.chooseDir(selectedFolder.toString())
    }

    function primary() {
        if (window.phase === "welcome" || window.phase === "failed")
            Setup.start()
        else if (window.phase === "done") {
            if (!window.removing)
                Setup.openApp()
            window.close()
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (disclosure.open)
                disclosure.open = false
            else if (window.phase !== "working")
                window.close()
        }
        Keys.onReturnPressed: if (!disclosure.open && window.phase !== "working") window.primary()
        Keys.onEnterPressed: if (!disclosure.open && window.phase !== "working") window.primary()

        Image {
            anchors.fill: parent
            source: "qrc:/brand/setup-bg.png"
            fillMode: Image.PreserveAspectCrop
            smooth: true
            opacity: window.dark ? 1.0 : 0.14
        }

        // There is no title bar, so the window moves from anywhere that
        // isn't a button or a link.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onPressed: window.startSystemMove()
        }

        // Close, in the corner.
        Item {
            id: closeButton
            anchors.top: parent.top
            anchors.right: parent.right
            width: 46
            height: 34
            visible: window.phase !== "working"
            Component.onCompleted: window.addCaptionHole(closeButton)
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Fechar")
            Rectangle {
                anchors.fill: parent
                color: "#C42B1C"
                opacity: closeArea.containsMouse ? 1 : 0
            }
            Text {
                anchors.centerIn: parent
                visible: Qt.platform.os === "windows"
                text: "\ue8bb"
                font.family: window.captionIconFont
                font.pixelSize: 10
                color: closeArea.containsMouse ? "#FFFFFF" : window.ink
            }
            Shape {
                anchors.centerIn: parent
                visible: Qt.platform.os !== "windows"
                width: 10
                height: 10
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: closeArea.containsMouse ? "#FFFFFF" : window.ink
                    strokeWidth: 1.25
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M 1 1 L 9 9 M 9 1 L 1 9" }
                }
            }
            MouseArea {
                id: closeArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: window.close()
            }
        }

        // The logo (installing) or the bee (removing), breathing while busy.
        Item {
            id: emblem
            width: 104
            height: 104
            anchors.horizontalCenter: parent.horizontalCenter
            y: 60
            opacity: window.phase === "done" && !window.removing ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 260 } }

            property real breath: 0
            SequentialAnimation on breath {
                running: window.animate && window.windowShown && emblem.visible
                    && window.phase === "working" && !window.removing
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 1; duration: 1500; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1; to: 0; duration: 1500; easing.type: Easing.InOutSine }
            }

            Image {
                anchors.centerIn: parent
                width: 96
                height: 96
                opacity: window.removing ? 0.55 : 1.0
                source: Setup.iconUrl
                sourceSize: Qt.size(192, 192)
                smooth: true
                mipmap: true
                scale: 1 + emblem.breath * 0.04
                Accessible.role: Accessible.Graphic
                Accessible.name: qsTr("Cloud Link")
            }
        }

        // ---- Welcome, working and failed ----
        Column {
            id: main
            anchors.horizontalCenter: parent.horizontalCenter
            y: 190
            width: 440
            spacing: 0
            visible: window.phase !== "done"

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: "Figtree"
                font.pixelSize: 28
                font.weight: Font.DemiBold
                color: window.ink
                text: window.phase === "failed"
                    ? (window.removing ? qsTr("Não foi possível desinstalar o Cloud Link") : qsTr("Não foi possível concluir a instalação"))
                    : window.phase === "working"
                    ? (window.action === "remove" ? qsTr("Desinstalando o Cloud Link")
                       : window.action === "update" ? qsTr("Atualizando o Cloud Link")
                       : qsTr("Instalando o Cloud Link"))
                    : window.removing ? qsTr("Desinstalar o Cloud Link?")
                    : "Cloud Link"
            }
            Item { width: 1; height: 4 }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: "Figtree"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: window.muted
                text: "Criado por Heber Freitas · PriceDEV"
            }
            Item { width: 1; height: 10 }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.25
                font.family: "Figtree"
                font.pixelSize: 15
                color: window.phase === "failed" ? window.danger : window.muted
                text: window.phase === "failed" ? Setup.message
                    : window.phase === "working" ? Setup.step
                    : window.removing
                    ? qsTr("Isso desinstala o Cloud Link e remove as configurações e pareamentos neste PC. Os arquivos recebidos continuam em %1.").arg(Setup.receivedFolder)
                    : Setup.kind === "update"
                    ? qsTr("Atualizar de %1 para %2. Suas configurações e pareamentos serão mantidos.").arg(Setup.installedVersion).arg(Setup.version)
                    : Setup.kind === "reinstall"
                    ? qsTr("A versão %1 já está instalada. Instale novamente para reparar.").arg(Setup.version)
                    : Setup.kind === "older"
                    ? qsTr("Este PC tem uma versão mais recente (%1). Instalar a %2 irá substituí-la.").arg(Setup.installedVersion).arg(Setup.version)
                    : qsTr("Seu celular Android e seu PC trabalhando como um só.")
            }

            // Progress.
            Item { width: 1; height: window.phase === "working" ? 26 : 0 }
            Rectangle {
                visible: window.phase === "working"
                anchors.horizontalCenter: parent.horizontalCenter
                width: 300
                height: 6
                radius: 3
                color: window.track
                Rectangle {
                    width: parent.width * Setup.progress
                    height: parent.height
                    radius: parent.radius
                    color: window.removing ? window.muted : window.honey
                    Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                }
                Accessible.role: Accessible.ProgressBar
                Accessible.name: Setup.step
            }

            // Why it went back to the start (permission declined).
            Item { width: 1; height: window.phase === "welcome" && Setup.message.length > 0 ? 14 : 0 }
            Text {
                visible: window.phase === "welcome" && Setup.message.length > 0
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.family: "Figtree"
                font.pixelSize: 13
                color: window.danger
                text: Setup.message
            }

            Item { width: 1; height: window.phase === "working" ? 0 : 30 }
            Row {
                visible: window.phase !== "working"
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12
                SetupButton {
                    text: window.phase === "failed" ? qsTr("Tentar novamente")
                        : window.action === "remove" ? qsTr("Desinstalar")
                        : window.action === "update" ? qsTr("Atualizar")
                        : window.action === "reinstall" ? qsTr("Reinstalar")
                        : qsTr("Instalar")
                    fill: window.removing ? window.ink : window.honey
                    ink: window.removing ? window.bg : window.onHoney
                    focusColor: window.honey
                    onClicked: window.primary()
                }
                SetupButton {
                    visible: window.removing || window.phase === "failed"
                    filled: false
                    text: window.removing && window.phase !== "failed" ? qsTr("Manter o Cloud Link") : qsTr("Fechar")
                    ink: window.ink
                    focusColor: window.honey
                    onClicked: window.close()
                }
            }

            // Whether setup adds a desktop shortcut (Windows; #102).
            Item { width: 1; height: shortcutChoice.visible ? 18 : 0 }
            Item {
                id: shortcutChoice
                visible: !window.removing && window.phase !== "working" && Qt.platform.os === "windows"
                anchors.horizontalCenter: parent.horizontalCenter
                width: shortcutRow.implicitWidth
                height: visible ? 24 : 0
                activeFocusOnTab: visible
                Accessible.role: Accessible.CheckBox
                Accessible.name: shortcutLabel.text
                Accessible.checkable: true
                Accessible.checked: Setup.desktopShortcut
                Accessible.onToggleAction: Setup.desktopShortcut = !Setup.desktopShortcut
                Accessible.onPressAction: Setup.desktopShortcut = !Setup.desktopShortcut
                Keys.onSpacePressed: Setup.desktopShortcut = !Setup.desktopShortcut

                Row {
                    id: shortcutRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    Rectangle {
                        width: 18
                        height: 18
                        radius: 5
                        anchors.verticalCenter: parent.verticalCenter
                        color: Setup.desktopShortcut ? window.honey : "transparent"
                        border.width: Setup.desktopShortcut ? 0 : 1.5
                        border.color: window.muted
                        Shape {
                            anchors.centerIn: parent
                            width: 10
                            height: 8
                            visible: Setup.desktopShortcut
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: window.onHoney
                                strokeWidth: 2
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg { path: "M 1 4 L 4 7 L 9 1" }
                            }
                        }
                    }
                    Text {
                        id: shortcutLabel
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Figtree"
                        font.pixelSize: 13
                        color: window.ink
                        text: qsTr("Adicionar atalho na área de trabalho")
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -5
                    radius: 8
                    color: "transparent"
                    border.width: 2
                    border.color: window.honey
                    visible: shortcutChoice.activeFocus
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Setup.desktopShortcut = !Setup.desktopShortcut
                }
            }

            // Where it goes (Windows; #102). A first install can pick another folder.
            Item { width: 1; height: placeRow.visible ? 12 : 0 }
            Row {
                id: placeRow
                visible: window.phase === "welcome" && !window.removing && Setup.installDir.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Text {
                    width: Math.min(implicitWidth, main.width - (changeDir.visible ? changeDir.implicitWidth + 8 : 0))
                    elide: Text.ElideMiddle
                    font.family: "Figtree"
                    font.pixelSize: 13
                    color: window.muted
                    text: qsTr("Será instalado em %1").arg(Setup.installDir)
                }
                Text {
                    id: changeDir
                    visible: Setup.canChooseDir
                    font.family: "Figtree"
                    font.pixelSize: 13
                    font.underline: changeArea.containsMouse || activeFocus
                    color: window.honey
                    text: qsTr("Alterar")
                    activeFocusOnTab: visible
                    Accessible.role: Accessible.Link
                    Accessible.name: qsTr("Alterar a pasta de instalação")
                    Accessible.onPressAction: dirPicker.open()
                    Keys.onSpacePressed: dirPicker.open()
                    Keys.onReturnPressed: dirPicker.open()
                    MouseArea {
                        id: changeArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: dirPicker.open()
                    }
                }
            }
            Text {
                visible: placeRow.visible && Setup.dirNote.length > 0
                width: parent.width
                topPadding: 4
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.family: "Figtree"
                font.pixelSize: 12
                color: Setup.dirRefused ? window.danger : window.muted
                text: Setup.dirNote
            }

            Item { width: 1; height: shortcutChoice.visible ? 14 : 18 }
            Text {
                id: details
                visible: window.phase === "welcome" && !window.removing
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: "Figtree"
                font.pixelSize: 13
                font.underline: detailsArea.containsMouse
                color: window.muted
                text: qsTr("O que será instalado")
                Accessible.role: Accessible.Link
                Accessible.name: text
                Accessible.onPressAction: disclosure.open = true
                MouseArea {
                    id: detailsArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: disclosure.open = true
                }
            }
        }

        // ---- Done ----
        Column {
            id: done
            anchors.horizontalCenter: parent.horizontalCenter
            y: window.removing ? 190 : 56
            width: 440
            spacing: 0
            visible: window.phase === "done"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 320 } }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: "Figtree"
                font.pixelSize: 28
                font.weight: Font.DemiBold
                color: window.ink
                text: window.removing ? qsTr("O Cloud Link foi desinstalado") : qsTr("O Cloud Link está pronto")
            }
            Item { width: 1; height: 8 }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.25
                font.family: "Figtree"
                font.pixelSize: 15
                color: window.muted
                text: window.removing
                    ? qsTr("Seus arquivos recebidos continuam salvos em %1.").arg(Setup.receivedFolder)
                    : qsTr("Agora instale o app Android. Aponte a câmera do celular para o QR Code abaixo para baixar.")
            }

            Item { width: 1; height: window.removing ? 0 : 20 }
            Rectangle {
                visible: !window.removing
                anchors.horizontalCenter: parent.horizontalCenter
                width: 148
                height: 148
                radius: 18
                color: "#FFFFFF"
                border.width: window.dark ? 0 : 1
                border.color: Qt.rgba(0.12, 0.10, 0.08, 0.10)
                Image {
                    anchors.centerIn: parent
                    width: 124
                    height: 124
                    source: Setup.qrUrl
                    sourceSize: Qt.size(248, 248)
                    smooth: false
                    Accessible.role: Accessible.Graphic
                    Accessible.name: qsTr("QR Code da página de download do app Android")
                }
            }
            Item { width: 1; height: window.removing ? 0 : 12 }
            Text {
                visible: !window.removing
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: "Figtree"
                font.pixelSize: 13
                font.underline: true
                color: window.honey
                text: "github.com/hebergutenberg/cloud-link/releases/latest"
                Accessible.role: Accessible.Link
                Accessible.name: qsTr("Abrir página de download do app Android")
                Accessible.onPressAction: Setup.openAndroidPage()
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Setup.openAndroidPage()
                }
            }

            Item { width: 1; height: 26 }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12
                SetupButton {
                    text: window.removing ? qsTr("Fechar") : qsTr("Abrir o Cloud Link")
                    fill: window.removing ? window.ink : window.honey
                    ink: window.removing ? window.bg : window.onHoney
                    focusColor: window.honey
                    onClicked: window.primary()
                }
                SetupButton {
                    visible: !window.removing
                    filled: false
                    text: qsTr("Fechar")
                    ink: window.ink
                    focusColor: window.honey
                    onClicked: window.close()
                }
            }
        }

        // ---- What this installs ----
        Rectangle {
            id: disclosure
            property bool open: false
            anchors.fill: parent
            color: Qt.rgba(window.bg.r, window.bg.g, window.bg.b, 0.72)
            opacity: open ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            MouseArea { anchors.fill: parent; onClicked: disclosure.open = false }

            Rectangle {
                anchors.centerIn: parent
                width: 500
                height: notes.implicitHeight + 64
                radius: 20
                color: window.panel
                border.width: 1
                border.color: Qt.rgba(window.ink.r, window.ink.g, window.ink.b, 0.10)
                MouseArea { anchors.fill: parent }

                Column {
                    id: notes
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 32
                    spacing: 12
                    Text {
                        font.family: "Figtree"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: window.ink
                        text: qsTr("O que será instalado")
                    }
                    Text {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        lineHeight: 1.3
                        font.family: "Figtree"
                        font.pixelSize: 14
                        color: window.muted
                        textFormat: Text.StyledText
                        text: qsTr("O Cloud Link será instalado em Arquivos de Programas (ou na pasta escolhida) para todos neste PC. O instalador também:")
                            + "<br>&#8226; " + qsTr("libera o acesso no Firewall do Windows em redes privadas para o celular conectar")
                            + "<br>&#8226; " + qsTr("adiciona uma tarefa para instalar atualizações automaticamente sem pedir permissão")
                            + "<br>&#8226; " + qsTr("adiciona atalho no Menu Iniciar e na área de trabalho (se marcado) e inicia com o Windows")
                            + "<br>&#8226; " + qsTr("adiciona o Cloud Link ao menu Compartilhar do Windows")
                            + "<br><br>" + qsTr("Verifica atualizações no GitHub uma vez por dia (pode desativar em Configurações). Fora isso, seu celular e PC falam apenas entre si.")
                    }
                    Text {
                        font.family: "Figtree"
                        font.pixelSize: 14
                        font.underline: true
                        color: window.honey
                        text: qsTr("Detalhes de privacidade")
                        Accessible.role: Accessible.Link
                        Accessible.name: text
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Links.open("privacy")
                        }
                    }
                }
            }
        }
    }
}

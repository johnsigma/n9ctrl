import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QtQuick.Window

Window {
    id: janela
    title: "N9Ctrl"
    visible: false                            // o Python decide quando mostrar
    width: 940; height: 720
    minimumWidth: 560; minimumHeight: 480
    color: Tema.noite
    signal fechada()
    onClosing: fechada()

    property string aba: "ruido"              // ruido | audio | voz | ajustes
    readonly property bool compacta: width < 760
    readonly property bool lido: Object.keys(ctl.estado.rec).length > 0
    readonly property string situacaoTexto: Tema.t({ permissao: "No access to the dongle", dongle: "Dongle not found",
        fone: "Headset off or out of range", ok: "Connected" }[ctl.situacao])
    property string ultima: "ruido"

    function ir(nova) { if (nova !== "ajustes") ultima = nova; aba = nova; rolagem.contentY = 0 }
    function avisar(texto) { aviso.texto = texto; aviso.visible = true; some.restart() }
    function confirmar(texto, sim, nao) { dialogo.texto = texto; dialogo.sim = sim; dialogo.nao = nao; dialogo.aceito = false; dialogo.open() }

    Connections {
        target: ctl
        function onConcluido(ok) { if (!ok) janela.avisar(Tema.t("The headset didn't confirm this change.")) }
    }

    component ItemLateral: T.AbstractButton {
        id: item
        property bool ativo: false
        property string sub
        property bool cartao: false
        property string svg
        Layout.fillWidth: true
        implicitHeight: cartao ? 58 : 40
        hoverEnabled: true
        Accessible.name: text
        background: Rectangle {
            radius: 10
            color: item.ativo || item.hovered ? Tema.painel2 : "transparent"
            border.color: item.ativo && item.cartao ? Tema.linhaForte : "transparent"
            Rectangle { visible: item.ativo && item.cartao; x: 1; y: 9; width: 3; height: parent.height - 18; radius: 2; color: Tema.rosa }
        }
        contentItem: Item {
            RowLayout {
                anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                spacing: 10
                Desenho {
                    miolo: item.svg; cor: item.cartao ? Tema.lilas : item.ativo ? Tema.texto : Tema.apagado
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    Layout.alignment: Qt.AlignVCenter | (janela.compacta ? Qt.AlignHCenter : Qt.AlignLeft)
                }
                ColumnLayout {
                    visible: !janela.compacta
                    spacing: 0
                    Texto { text: item.text; font.weight: Font.DemiBold; color: item.cartao || item.ativo ? Tema.texto : Tema.apagado; elide: Text.ElideRight; Layout.fillWidth: true }
                    Texto { text: item.sub; visible: text; color: Tema.apagado; font.pixelSize: 12; elide: Text.ElideRight; Layout.fillWidth: true }
                }
            }
        }
        Foco { anchors.margins: 0; radius: 10 }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {                           // lateral
            Layout.fillHeight: true
            Layout.preferredWidth: janela.compacta ? 64 : 236
            gradient: Gradient {
                GradientStop { position: 0; color: Tema.painel }
                GradientStop { position: 1; color: Tema.noite }
            }
            Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Tema.linha }
            ColumnLayout {
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: janela.compacta ? 8 : 12; topMargin: 20 }
                spacing: 8
                Row {
                    Layout.alignment: janela.compacta ? Qt.AlignHCenter : Qt.AlignLeft
                    Layout.leftMargin: janela.compacta ? 0 : 6
                    Layout.bottomMargin: 12
                    spacing: 10
                    Image { source: "../icone.svg"; width: 26; height: 26; sourceSize { width: 52; height: 52 } }
                    Row {
                        visible: !janela.compacta
                        anchors.verticalCenter: parent.verticalCenter
                        Texto { text: "N9"; color: Tema.rosa; font { family: Tema.display; pixelSize: 17; weight: Font.Normal } }
                        Texto { text: "Ctrl"; color: Tema.ciano; font { family: Tema.display; pixelSize: 17; weight: Font.Normal } }
                    }
                }
                Titulo { text: Tema.t("Devices"); visible: !janela.compacta; Layout.leftMargin: 6; topPadding: 0 }
                ItemLateral {
                    cartao: true
                    text: "AKG N9 Hybrid"
                    ativo: janela.aba !== "ajustes"
                    sub: ctl.situacao === "ok" ? Tema.t("Connected") + (ctl.estado.bateria != null ? " · " + ctl.estado.bateria + "%" : "")
                         : ctl.situacao === "fone" ? Tema.t("Headset off") : janela.situacaoTexto
                    svg: '<path d="M4 14v-2a8 8 0 0 1 16 0v2"/><rect x="3" y="14" width="4" height="6" rx="1.5"/><rect x="17" y="14" width="4" height="6" rx="1.5"/>'
                    onClicked: janela.ir(janela.ultima)
                }
                Rectangle { Layout.fillWidth: true; Layout.margins: 6; implicitHeight: 1; color: Tema.linha }
                ItemLateral {
                    objectName: "ajustes"
                    text: Tema.t("Settings")
                    ativo: janela.aba === "ajustes"
                    svg: '<circle cx="12" cy="12" r="3.2"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>'
                    onClicked: janela.ir("ajustes")
                }
            }
        }

        ColumnLayout {
            spacing: 0
            Topo { visible: janela.aba !== "ajustes"; Layout.fillWidth: true }
            Item {                            // abas
                visible: janela.aba !== "ajustes"
                Layout.fillWidth: true
                implicitHeight: 54
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.linha }
                Row {
                    x: janela.compacta ? 22 : 34
                    anchors.bottom: parent.bottom
                    spacing: 6
                    Repeater {
                        model: [["ruido", "Noise"], ["audio", "Audio"], ["voz", "Voice & system"]]
                        T.AbstractButton {
                            id: abaBotao
                            required property var modelData
                            readonly property bool ativo: janela.aba === modelData[0]
                            text: Tema.t(modelData[1])
                            implicitWidth: rotulo.implicitWidth + 32
                            implicitHeight: 40
                            hoverEnabled: true
                            onClicked: janela.ir(modelData[0])
                            contentItem: Texto {
                                id: rotulo
                                text: abaBotao.text; font.weight: Font.Bold
                                color: abaBotao.ativo || abaBotao.hovered ? Tema.texto : Tema.apagado
                                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                            }
                            background: Item {
                                Rectangle { visible: abaBotao.ativo; anchors.bottom: parent.bottom; width: parent.width; height: 2; color: Tema.rosa }
                            }
                            Foco { anchors.margins: 2 }
                        }
                    }
                }
            }
            Flickable {
                id: rolagem
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentHeight: corpo.height + 40
                T.ScrollBar.vertical: T.ScrollBar {
                    id: trilha
                    width: 8
                    visible: size < 1
                    contentItem: Rectangle { implicitWidth: 6; radius: 3; color: trilha.pressed ? Tema.linhaForte : Tema.linha }
                }
                Loader {
                    id: corpo
                    x: janela.compacta ? 22 : 34; y: 18
                    width: Math.min(rolagem.width - 2 * x, 1032)
                    sourceComponent: janela.aba === "ajustes" ? telaAjustes
                        : ctl.situacao !== "ok" || !janela.lido ? telaVazia
                        : janela.aba === "audio" ? telaAudio : janela.aba === "voz" ? telaVoz : telaRuido
                }
            }
        }
    }

    Component { id: telaRuido; AbaRuido {} }
    Component { id: telaAudio; AbaAudio {} }
    Component { id: telaVoz; AbaVoz {} }
    Component { id: telaAjustes; Ajustes {} }
    Component {
        id: telaVazia
        ColumnLayout {
            spacing: 8
            Texto {
                text: ctl.situacao === "ok" ? Tema.t("Reading the headset's features…") : janela.situacaoTexto
                font { family: Tema.display; pixelSize: 20; weight: Font.Normal }
                horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; Layout.fillWidth: true; Layout.topMargin: 50
            }
            Texto {
                text: Tema.t({ permissao: "Install the udev rule and plug the dongle in again.", dongle: "Plug in the USB dongle of the headset.",
                              fone: "Turn the headset on and wait for it to connect to the dongle.", ok: "" }[ctl.situacao])
                color: Tema.apagado; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; Layout.fillWidth: true
            }
        }
    }

    Rectangle {                               // aviso
        id: aviso
        property string texto
        visible: false
        anchors { right: parent.right; bottom: parent.bottom; margins: 18 }
        width: Math.min(rotuloAviso.implicitWidth + 28, 340); height: rotuloAviso.height + 22
        radius: 10; color: Tema.painel2; border.color: Tema.perigo
        Texto { id: rotuloAviso; x: 14; y: 11; width: Math.min(implicitWidth, 312); text: aviso.texto; wrapMode: Text.Wrap }
        Timer { id: some; interval: 3500; onTriggered: aviso.visible = false }
    }

    T.Popup {                                 // confirmacao
        id: dialogo
        property string texto
        property var sim
        property var nao
        property bool aceito
        modal: true; focus: true
        parent: T.Overlay.overlay
        x: (janela.width - width) / 2; y: (janela.height - height) / 2
        width: 380; height: conteudo.implicitHeight + 44
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
        onClosed: aceito ? sim() : nao()
        T.Overlay.modal: Rectangle { color: "#b0000000" }
        background: Rectangle { radius: 12; color: Tema.painel2; border.color: Tema.linhaForte }
        ColumnLayout {
            id: conteudo
            x: 22; y: 22; width: 336
            spacing: 18
            Texto { text: dialogo.texto; wrapMode: Text.Wrap; Layout.fillWidth: true }
            Row {
                Layout.alignment: Qt.AlignRight
                spacing: 8
                Chip { text: Tema.t("Cancel"); focus: true; onClicked: dialogo.close() }
                Chip { text: Tema.t("Continue"); ativo: true; onClicked: { dialogo.aceito = true; dialogo.close() } }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// Cartao de um modo de ruido.
T.AbstractButton {
    id: raiz
    required property string modo
    property string desc
    property string svg                      // miolo do desenho 28x28
    property color cor1
    property color cor2
    property color corIcone
    readonly property bool ativo: ctl.situacao === "ok" && ctl.estado.modo === modo

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.preferredWidth: 1
    implicitHeight: corpo.implicitHeight + 30
    enabled: ctl.situacao === "ok" && !ctl.ocupado
    opacity: ctl.situacao === "ok" ? 1 : .45
    hoverEnabled: true
    Accessible.checkable: true
    Accessible.checked: ativo
    onClicked: if (!ativo) ctl.definirModo(modo)

    background: Item {
        Repeater {                           // brilho em volta do modo ativo
            model: raiz.ativo ? 4 : 0
            Rectangle {
                required property int index
                anchors { fill: parent; margins: -2 * (index + 1) }
                radius: 10 + 2 * (index + 1)
                color: raiz.cor1
                opacity: .07
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: 10
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: raiz.ativo ? raiz.cor1 : raiz.hovered ? Tema.linhaForte : Tema.linha }
                GradientStop { position: 1; color: raiz.ativo ? raiz.cor2 : raiz.hovered ? Tema.linhaForte : Tema.linha }
            }
        }
        Rectangle { anchors { fill: parent; margins: 1 } radius: 9; color: raiz.ativo ? Tema.painel2 : Tema.painel }
    }
    contentItem: Item {
        ColumnLayout {
            id: corpo
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 15 }
            spacing: 2
            Desenho { miolo: raiz.svg; caixa: 28; cor: raiz.ativo ? raiz.corIcone : Tema.apagado; Layout.preferredWidth: 28; Layout.preferredHeight: 28; Layout.bottomMargin: 8 }
            Texto { text: raiz.text; font { pixelSize: 15; weight: Font.Bold } wrapMode: Text.Wrap; Layout.fillWidth: true }
            Texto { text: raiz.desc; color: Tema.apagado; font.pixelSize: 12; wrapMode: Text.Wrap; Layout.fillWidth: true }
        }
    }
    Foco { radius: 13 }
}

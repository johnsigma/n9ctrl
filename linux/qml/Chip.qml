import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: raiz
    property bool ativo: false
    implicitWidth: rotulo.implicitWidth + 28
    implicitHeight: 30
    hoverEnabled: true
    Accessible.checkable: true
    Accessible.checked: ativo
    background: Rectangle {
        radius: 15
        color: "transparent"
        border.color: raiz.ativo ? Tema.rosa : raiz.hovered ? Tema.linhaForte : Tema.linha
        gradient: raiz.ativo ? cheio : null
        Gradient {
            id: cheio
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#5c1036" }
            GradientStop { position: 1; color: "#321264" }
        }
    }
    contentItem: Texto {
        id: rotulo
        text: raiz.text
        font.pixelSize: 13
        color: raiz.ativo ? "white" : raiz.hovered ? Tema.texto : Tema.apagado
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Foco { radius: 18 }
}

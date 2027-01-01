import QtQuick
import QtQuick.Templates as T

// Controle deslizante. So envia ao fone quando o usuario solta (ou para de usar o teclado).
Row {
    id: raiz
    property real valor: 0
    property alias de: barra.from
    property alias ate: barra.to
    property bool sinal: false
    property string nome
    signal pedido(int novo)
    spacing: 12

    function enviar() {
        const novo = Math.round(barra.value)
        if (novo !== raiz.valor) raiz.pedido(novo)
    }

    T.Slider {
        id: barra
        width: 190; height: 24
        stepSize: 1
        snapMode: T.Slider.SnapAlways
        value: raiz.valor
        opacity: enabled || ctl.ocupado ? 1 : .35
        Accessible.name: raiz.nome
        onPressedChanged: if (!pressed) { espera.stop(); raiz.enviar() }
        onMoved: if (!pressed) espera.restart()
        background: Rectangle {
            y: 9; width: barra.width; height: 6; radius: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Tema.azul }
                GradientStop { position: .55; color: Tema.lilas }
                GradientStop { position: 1; color: Tema.rosa }
            }
        }
        handle: Rectangle {
            x: barra.visualPosition * (barra.width - width)
            y: 3; width: 18; height: 18; radius: 9
            color: "white"
            border { width: 2; color: Tema.rosa }
            Rectangle { anchors { fill: parent; margins: -4 } z: -1; radius: 13; color: Tema.rosa; opacity: .28 }
        }
        Foco {}
    }
    Texto {
        readonly property int n: Math.round(barra.value)
        width: 30; height: 24
        text: (raiz.sinal && n > 0 ? "+" : "") + n
        font.family: Tema.display
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Timer { id: espera; interval: 500; onTriggered: raiz.enviar() }
    Connections {
        target: ctl
        function onConcluido() { if (!barra.pressed) barra.value = Qt.binding(() => raiz.valor) }
    }
}

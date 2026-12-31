import QtQuick
import QtQuick.Templates as T

T.Switch {
    id: raiz
    implicitWidth: 42
    implicitHeight: 24
    opacity: enabled || ctl.ocupado ? 1 : .4
    indicator: Rectangle {
        anchors.fill: parent
        radius: 12
        color: raiz.checked ? Tema.rosa : Tema.linha
        Behavior on color { ColorAnimation { duration: 150 } }
        Rectangle {                          // brilho
            anchors { fill: parent; margins: -3 }
            z: -1; radius: 15; color: Tema.rosa; opacity: .22; visible: raiz.checked
        }
        Rectangle {
            x: raiz.checked ? 21 : 3
            y: 3; width: 18; height: 18; radius: 9
            color: raiz.checked ? "white" : Tema.apagado
            Behavior on x { NumberAnimation { duration: 150 } }
        }
    }
    Foco { radius: 15 }
}

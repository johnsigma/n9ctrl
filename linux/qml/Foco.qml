import QtQuick

// Contorno de foco do teclado.
Rectangle {
    anchors.fill: parent
    anchors.margins: -3
    radius: 8
    color: "transparent"
    border { width: 2; color: Tema.ciano }
    visible: parent.visualFocus === true
}

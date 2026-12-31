import QtQuick
import QtQuick.Layouts

// Cartao com uma linha por funcao, separadas por um fio.
Rectangle {
    id: raiz
    default property alias linhas: coluna.data
    Layout.fillWidth: true
    implicitHeight: coluna.implicitHeight + 2
    radius: 12
    color: Tema.grupo
    border.color: Tema.linha

    ColumnLayout {
        id: coluna
        anchors { fill: parent; margins: 1 }
        spacing: 0
    }
}

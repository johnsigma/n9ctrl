import QtQuick
import QtQuick.Layouts

// Nome e descricao a esquerda, controles a direita (ou embaixo, se a janela for estreita).
Item {
    id: raiz
    property string nome
    property string desc
    property string aviso
    default property alias controles: caixa.data
    readonly property bool estreita: width < 460 && caixa.implicitWidth > 120
    // fio de cima: some na primeira linha visivel do grupo
    readonly property bool primeira: y <= 0

    Layout.fillWidth: true
    implicitHeight: grade.implicitHeight + 24

    Rectangle { visible: !raiz.primeira; width: parent.width; height: 1; color: Tema.linha }
    GridLayout {
        id: grade
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 16; rightMargin: 16 }
        columns: raiz.estreita ? 1 : 2
        columnSpacing: 14
        rowSpacing: 10
        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true
            Texto { text: raiz.nome; font.weight: Font.DemiBold; wrapMode: Text.Wrap; Layout.fillWidth: true }
            Texto { text: raiz.desc; visible: text; color: Tema.apagado; font.pixelSize: 12; wrapMode: Text.Wrap; Layout.fillWidth: true }
            Texto { text: raiz.aviso; visible: text; color: Tema.rosa; font.pixelSize: 11; wrapMode: Text.Wrap; Layout.fillWidth: true }
        }
        RowLayout { id: caixa; spacing: 12; opacity: ctl.ocupado ? .6 : 1 }
    }
}

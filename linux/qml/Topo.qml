import QtQuick
import QtQuick.Layouts

// Cabecalho synthwave: sol, horizonte, grade e a bateria.
Rectangle {
    id: raiz
    readonly property var bateria: ctl.situacao === "ok" ? ctl.estado.bateria : null
    readonly property bool temBateria: bateria !== null && bateria !== undefined
    implicitHeight: 214
    clip: true
    gradient: Gradient {
        GradientStop { position: 0; color: "#05010c" }
        GradientStop { position: .62; color: "#14042c" }
        GradientStop { position: 1; color: "#25073f" }
    }

    Canvas {                                 // grade em perspectiva
        id: grade
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * .46
        onPaint: {
            const c = getContext("2d"), w = width, h = height, topo = h * .3
            c.reset()
            c.lineWidth = 1
            for (let i = 0; i <= 9; i++) {
                const p = i / 9, y = topo + (h - topo) * p * p
                c.strokeStyle = Qt.rgba(.725, .404, 1, .12 + .4 * p)
                c.beginPath(); c.moveTo(0, y); c.lineTo(w, y); c.stroke()
            }
            const g = c.createLinearGradient(0, topo, 0, h)
            g.addColorStop(0, Qt.rgba(.18, .36, 1, .05)); g.addColorStop(1, Qt.rgba(.18, .36, 1, .65))
            c.strokeStyle = g
            for (let x = -30; x <= 30; x++) {
                c.beginPath(); c.moveTo(w / 2 + x * 48, topo); c.lineTo(w / 2 + x * 120, h); c.stroke()
            }
        }
    }
    Rectangle { y: parent.height * .54 - 5; width: parent.width; height: 12; color: Tema.rosa; opacity: .12 }
    Rectangle { y: parent.height * .54; width: parent.width; height: 2; color: Tema.rosa; opacity: .8 }

    Canvas {                                 // sol: brilha mais com a bateria cheia
        visible: raiz.width > 620
        x: raiz.width - 175 - 128 - 20; y: 20
        width: 168; height: 168
        opacity: .25 + .75 * (raiz.temBateria ? raiz.bateria / 100 : .3)
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const halo = c.createRadialGradient(84, 84, 50, 84, 84, 84)
            halo.addColorStop(0, Qt.rgba(1, .16, .43, .45)); halo.addColorStop(1, Qt.rgba(1, .16, .43, 0))
            c.fillStyle = halo; c.fillRect(0, 0, 168, 168)
            const g = c.createLinearGradient(0, 20, 0, 148)
            g.addColorStop(0, "#ffd1f0"); g.addColorStop(.38, "#ff71ce"); g.addColorStop(.7, "#b967ff"); g.addColorStop(1, "#7b2ff7")
            c.fillStyle = g
            for (const [a, b] of [[0, .5], [.54, .61], [.66, .72], [.79, .84], [.92, 1]]) {
                c.save(); c.beginPath(); c.rect(0, 20 + 128 * a, 168, 128 * (b - a)); c.clip()
                c.beginPath(); c.arc(84, 84, 64, 0, 2 * Math.PI); c.fill(); c.restore()
            }
        }
    }

    ColumnLayout {
        anchors { left: parent.left; top: parent.top; right: placar.left; leftMargin: 34; topMargin: 28; rightMargin: 16 }
        spacing: 8
        Texto { text: "AKG N9 Hybrid"; font { family: Tema.display; pixelSize: 26; weight: Font.Normal } elide: Text.ElideRight; Layout.fillWidth: true }
        Row {
            spacing: 7
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 7; height: 7; radius: 4
                color: ctl.situacao === "ok" ? Tema.ok : ctl.situacao === "fone" ? "#ffb547" : Tema.fraco
            }
            Texto { text: janela.situacaoTexto; color: "#cbbef5"; font.pixelSize: 13 }
        }
        Texto { text: Tema.t("USB 2.4 GHz dongle"); visible: ctl.situacao === "ok"; color: "#cbbef5"; font.pixelSize: 13 }
    }

    Column {
        id: placar
        anchors { right: parent.right; top: parent.top; rightMargin: 34; topMargin: 26 }
        spacing: 8
        Row {
            anchors.right: parent.right
            Texto { id: numero; text: raiz.temBateria ? raiz.bateria : "––"; color: "#ffd9ef"; font { family: Tema.display; pixelSize: 46; weight: Font.Normal } }
            Texto { text: "%"; visible: raiz.temBateria; color: "#ffb3df"; font { family: Tema.display; pixelSize: 22; weight: Font.Normal } anchors.baseline: numero.baseline }
        }
        Row {
            anchors.right: parent.right
            spacing: 3
            Repeater {
                model: 10
                Rectangle {
                    required property int index
                    width: 9; height: 16; radius: 2
                    color: raiz.temBateria && index < Math.ceil(raiz.bateria / 10) ? (raiz.bateria <= 15 ? Tema.perigo : Tema.ok) : Tema.linha
                }
            }
        }
        Titulo { text: Tema.t("Battery"); color: Tema.apagado; topPadding: 0; anchors.right: parent.right }
    }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.linhaForte }
}

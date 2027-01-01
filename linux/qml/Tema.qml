pragma Singleton
import QtQuick

// Mesmas cores e fontes de ui/app.css (versao Windows).
QtObject {
    readonly property color noite: "#05010c"
    readonly property color painel: "#0d0520"
    readonly property color painel2: "#150a2f"
    readonly property color grupo: "#0a0319"
    readonly property color linha: "#261650"
    readonly property color linhaForte: "#5b2bd6"
    readonly property color rosa: "#ff2a6d"
    readonly property color ciano: "#05d9e8"
    readonly property color lilas: "#b967ff"
    readonly property color azul: "#2d5bff"
    readonly property color texto: "#ece6ff"
    readonly property color apagado: "#9384c4"
    readonly property color fraco: "#6b5b95"
    readonly property color perigo: "#ff4d6d"
    readonly property color ok: "#3ef0b0"
    readonly property string fonte: "Chakra Petch"
    readonly property string display: "Audiowide"

    // Ler ctl.idioma faz os textos serem refeitos quando o idioma muda.
    function t(s) { return ctl.idioma ? ctl.t(s) : s }
}

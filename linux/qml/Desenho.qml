import QtQuick

// Icone de linha, com o mesmo SVG da versao Windows, na cor pedida.
Image {
    property string miolo
    property int caixa: 24
    property color cor: Tema.apagado
    width: caixa; height: caixa
    sourceSize { width: caixa * 2; height: caixa * 2 }
    source: "data:image/svg+xml;utf8," + encodeURIComponent(
        `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${caixa} ${caixa}" fill="none" stroke="${cor}" stroke-width="2" stroke-linecap="round">${miolo}</svg>`)
}

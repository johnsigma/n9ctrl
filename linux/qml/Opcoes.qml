import QtQuick

// Opcoes de uma funcao do fone. opcoes: [[valor, texto], ...]
Row {
    id: raiz
    required property string chave
    property string sub: ""                  // campo dentro de um valor composto
    required property var opcoes
    property var perguntas: ({})             // valor -> pergunta a confirmar antes de enviar
    readonly property var valor: ctl.estado.rec[chave]
    readonly property var atual: valor === undefined ? undefined : (sub ? valor[sub] : valor)
    spacing: 6
    Repeater {
        model: raiz.opcoes
        Chip {
            required property var modelData
            text: Tema.t(modelData[1])
            ativo: raiz.atual === modelData[0]
            enabled: !ctl.ocupado
            onClicked: {
                if (ativo) return
                const v = modelData[0], enviar = () => ctl.definir(raiz.chave, raiz.sub ? { [raiz.sub]: v } : v)
                if (raiz.perguntas[v]) janela.confirmar(raiz.perguntas[v], enviar, () => {})
                else enviar()
            }
        }
    }
}

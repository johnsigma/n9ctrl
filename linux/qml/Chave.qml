import QtQuick

// Interruptor de uma funcao do fone. Depois de cada comando volta a mostrar o valor lido do fone.
Interruptor {
    id: raiz
    required property string chave
    property bool composto: false            // valor no formato { on, ... }
    property bool confirmar: false           // true: so avisa por confirmacao(), sem enviar
    signal confirmacao(int novo)
    readonly property var valor: ctl.estado.rec[chave]
    readonly property bool ligado: valor !== undefined && (composto ? valor.on : valor) == 1

    enabled: !ctl.ocupado
    checked: ligado
    onToggled: {
        const novo = checked ? 1 : 0
        if (confirmar) confirmacao(novo)
        else ctl.definir(chave, composto ? { on: novo } : novo)
    }

    function sincronizar() { checked = Qt.binding(() => raiz.ligado) }
    Connections {
        target: ctl
        function onConcluido() { raiz.sincronizar() }
    }
}

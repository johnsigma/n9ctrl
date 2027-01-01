import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: raiz
    readonly property var rec: ctl.estado.rec
    spacing: 12

    Titulo { text: Tema.t("Noise control") }
    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Modo {
            modo: "anc"; text: Tema.t("Noise cancelling"); desc: Tema.t("Blocks the noise around you")
            svg: '<path d="M14 4a10 10 0 1 0 0 20 10 10 0 0 0 0-20z"/><path d="M7 21L21 7"/><path d="M10 14h8" opacity=".5"/>'
            cor1: Tema.rosa; cor2: Tema.lilas; corIcone: "#ff71ce"
        }
        Modo {
            modo: "ambiente"; text: Tema.t("Ambient sound"); desc: Tema.t("Lets outside sound in")
            svg: '<path d="M9 9a7 7 0 0 1 10 0M5.5 5.5a12 12 0 0 1 17 0"/><circle cx="14" cy="15" r="2.4"/><path d="M14 17.5V24"/>'
            cor1: Tema.ciano; cor2: Tema.azul; corIcone: Tema.ciano
        }
        Modo {
            modo: "off"; text: Tema.t("Off"); desc: Tema.t("Pure sound, uses less battery")
            svg: '<path d="M14 4v9"/><path d="M8.3 8.3a8 8 0 1 0 11.4 0"/>'
            cor1: Tema.lilas; cor2: Tema.fraco; corIcone: Tema.lilas
        }
    }

    Titulo { text: Tema.t("Customize ANC") }
    Grupo {
        Linha {
            nome: Tema.t("Adaptive ANC"); desc: Tema.t("Adjusts cancelling to the noise around you")
            Chave { chave: "anc_adapt"; Accessible.name: Tema.t("Adaptive ANC") }
        }
        Linha {
            nome: Tema.t("Auto compensation"); desc: Tema.t("Adjusts cancelling to how the headset sits on your ears")
            Chave { chave: "auto_comp"; Accessible.name: Tema.t("Auto compensation") }
        }
        Linha {
            visible: ctl.estado.modo === "anc" && raiz.rec.anc_nivel !== undefined
            nome: Tema.t("ANC level"); desc: Tema.t("Cancelling strength (1 to 7)")
            aviso: raiz.rec.anc_adapt === 1 ? Tema.t("Turn off Adaptive ANC to adjust manually.") : ""
            Nivel {
                nome: Tema.t("ANC level"); de: 1; ate: 7
                enabled: !ctl.ocupado && raiz.rec.anc_adapt !== 1
                valor: raiz.rec.anc_nivel ?? 1
                onPedido: novo => ctl.definir("anc_nivel", novo)
            }
        }
        Linha {
            visible: ctl.estado.modo === "ambiente" && raiz.rec.amb_nivel !== undefined
            nome: Tema.t("Ambient sound level"); desc: Tema.t("How much outside sound comes in (1 to 7)")
            Nivel {
                nome: Tema.t("Ambient sound level"); de: 1; ate: 7
                enabled: !ctl.ocupado
                valor: raiz.rec.amb_nivel ?? 1
                onPedido: novo => ctl.definir("amb_nivel", novo)
            }
        }
    }

    Titulo { text: Tema.t("Balance") }
    Grupo {
        Linha {
            nome: Tema.t("Left/right balance"); desc: Tema.t("Shifts the sound to one side (−16 left, +16 right)")
            Chave { chave: "balanco"; composto: true; Accessible.name: Tema.t("Left/right balance") }
            Nivel {
                nome: Tema.t("Left/right balance"); sinal: true; de: -16; ate: 16
                enabled: !ctl.ocupado && raiz.rec.balanco?.on == 1
                valor: (raiz.rec.balanco?.nivel ?? 100) - 100
                onPedido: novo => ctl.definir("balanco", { nivel: novo + 100 })
            }
        }
    }
}

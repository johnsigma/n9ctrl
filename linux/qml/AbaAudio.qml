import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    Titulo { text: ctl.t("Entertainment") }
    Grupo {
        Linha {
            nome: ctl.t("Hi-Res audio"); desc: ctl.t("The headset restarts when you change this")
            Chave {
                id: hires
                chave: "hires"; confirmar: true; Accessible.name: ctl.t("Hi-Res audio")
                onConfirmacao: novo => janela.confirmar(
                    ctl.t("The headset will restart to change Hi-Res. Continue?"),
                    () => ctl.definir("hires", novo), () => hires.sincronizar())
            }
        }
        Linha {
            nome: ctl.t("Spatial sound"); desc: ctl.t("3D audio")
            Chave { chave: "audio3d"; composto: true; Accessible.name: ctl.t("Spatial sound") }
            Opcoes { chave: "audio3d"; sub: "tipo"; opcoes: [[2, "Movie"], [1, "Music"], [3, "Game"]] }
        }
        Linha {
            nome: ctl.t("Low-volume dynamic EQ"); desc: ctl.t("Boosts bass when the volume is low (subtle effect)")
            Chave { chave: "eq_baixo"; Accessible.name: ctl.t("Low-volume dynamic EQ") }
        }
        Linha {
            nome: ctl.t("Maximum volume control"); desc: ctl.t("Protects your hearing with a volume limit")
            Chave { chave: "safesound"; Accessible.name: ctl.t("Maximum volume control") }
        }
    }
    Titulo { text: ctl.t("Call mode") }
    Grupo {
        Linha {
            nome: ctl.t("Active profile"); desc: ctl.t("When the call ends, switch back to Entertainment")
            Opcoes { chave: "modo_audio"; opcoes: [[8, "Entertainment"], [9, "Call"]] }
        }
        Linha {
            nome: ctl.t("Sound level optimizer"); desc: ctl.t("Controls the volume peaks you hear")
            Chave { chave: "limitador"; Accessible.name: ctl.t("Sound level optimizer") }
        }
        Linha {
            nome: ctl.t("Sound settings"); desc: ctl.t("How other people's voices sound in a call")
            Opcoes { chave: "efeito_som"; opcoes: [[5, "Natural"], [6, "Boosted treble"], [7, "Boosted bass"]] }
        }
        Linha {
            nome: ctl.t("Voice settings"); desc: ctl.t("How your voice is sent in a call")
            Opcoes { chave: "efeito_mic"; opcoes: [[1, "Natural"], [2, "Powerful"], [3, "Bright"]] }
        }
    }
}

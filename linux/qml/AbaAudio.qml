import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    Titulo { text: Tema.t("Entertainment") }
    Grupo {
        Linha {
            nome: Tema.t("Hi-Res audio"); desc: Tema.t("The headset restarts when you change this")
            Chave {
                id: hires
                chave: "hires"; confirmar: true; Accessible.name: Tema.t("Hi-Res audio")
                onConfirmacao: novo => janela.confirmar(
                    Tema.t("The headset will restart to change Hi-Res. Continue?"),
                    () => ctl.definir("hires", novo), () => hires.sincronizar())
            }
        }
        Linha {
            nome: Tema.t("Spatial sound"); desc: Tema.t("3D audio")
            Chave { chave: "audio3d"; composto: true; Accessible.name: Tema.t("Spatial sound") }
            Opcoes { chave: "audio3d"; sub: "tipo"; opcoes: [[2, "Movie"], [1, "Music"], [3, "Game"]] }
        }
        Linha {
            nome: Tema.t("Low-volume dynamic EQ"); desc: Tema.t("Boosts bass when the volume is low (subtle effect)")
            Chave { chave: "eq_baixo"; Accessible.name: Tema.t("Low-volume dynamic EQ") }
        }
        Linha {
            nome: Tema.t("Maximum volume control"); desc: Tema.t("Protects your hearing with a volume limit")
            Chave { chave: "safesound"; Accessible.name: Tema.t("Maximum volume control") }
        }
    }
    Titulo { text: Tema.t("Call mode") }
    Grupo {
        Linha {
            nome: Tema.t("Active profile"); desc: Tema.t("When the call ends, switch back to Entertainment")
            Opcoes { chave: "modo_audio"; opcoes: [[8, "Entertainment"], [9, "Call"]] }
        }
        Linha {
            nome: Tema.t("Sound level optimizer"); desc: Tema.t("Controls the volume peaks you hear")
            Chave { chave: "limitador"; Accessible.name: Tema.t("Sound level optimizer") }
        }
        Linha {
            nome: Tema.t("Sound settings"); desc: Tema.t("How other people's voices sound in a call")
            Opcoes { chave: "efeito_som"; opcoes: [[5, "Natural"], [6, "Boosted treble"], [7, "Boosted bass"]] }
        }
        Linha {
            nome: Tema.t("Voice settings"); desc: Tema.t("How your voice is sent in a call")
            Opcoes { chave: "efeito_mic"; opcoes: [[1, "Natural"], [2, "Powerful"], [3, "Bright"]] }
        }
    }
}

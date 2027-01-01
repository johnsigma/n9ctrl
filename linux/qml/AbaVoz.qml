import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    Titulo { text: Tema.t("Connection") }
    Grupo {
        Linha {
            nome: Tema.t("Headset output"); desc: Tema.t("Choose whether the headset plays through the USB dongle or Bluetooth")
            aviso: ctl.estado.rec.fonte === 2 ? Tema.t("Active source right now") + ": " + Tema.t("P2 cable") : ""
            Opcoes {
                chave: "fonte"; opcoes: [[1, "USB dongle"], [0, "Bluetooth"]]
                perguntas: ({ 0: Tema.t("The headset will play audio from the device connected over Bluetooth instead of this PC. You can switch back to the dongle here. Continue?") })
            }
        }
    }
    Titulo { text: Tema.t("Microphone & voice") }
    Grupo {
        Linha {
            nome: Tema.t("Smart Talk"); desc: Tema.t("Pauses and lets ambient sound in when you speak. The official app only enables it on Bluetooth")
            Chave { chave: "smart_talk"; composto: true; Accessible.name: Tema.t("Smart Talk") }
        }
        Linha {
            nome: Tema.t("Chat optimizer"); desc: Tema.t("Internal headset feature; the official app doesn't show it")
            Chave { chave: "chat_opt"; Accessible.name: Tema.t("Chat optimizer") }
        }
        Linha {
            nome: Tema.t("Voice prompts"); desc: Tema.t("Headset voice when powering on, connecting, etc.")
            Chave { chave: "voice_prompt"; Accessible.name: Tema.t("Voice prompts") }
        }
    }
    Titulo { text: Tema.t("System") }
    Grupo {
        Linha {
            nome: Tema.t("Auto power off"); desc: Tema.t("Turns the headset off after a while idle")
            Chave { chave: "auto_off"; composto: true; Accessible.name: Tema.t("Auto power off") }
            Opcoes { chave: "auto_off"; sub: "min"; opcoes: [[30, "30 min"], [60, "1 h"], [120, "2 h"]] }
        }
    }
}

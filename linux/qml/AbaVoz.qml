import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    Titulo { text: ctl.t("Connection") }
    Grupo {
        Linha {
            nome: ctl.t("Headset output"); desc: ctl.t("Choose whether the headset plays through the USB dongle or Bluetooth")
            aviso: ctl.estado.rec.fonte === 2 ? ctl.t("Active source right now") + ": " + ctl.t("P2 cable") : ""
            Opcoes {
                chave: "fonte"; opcoes: [[1, "USB dongle"], [0, "Bluetooth"]]
                perguntas: ({ 0: ctl.t("The headset will leave the dongle and play over Bluetooth. N9Ctrl loses control until you switch back to the dongle (from the phone app or the headset button). Continue?") })
            }
        }
    }
    Titulo { text: ctl.t("Microphone & voice") }
    Grupo {
        Linha {
            nome: ctl.t("Smart Talk"); desc: ctl.t("Pauses and lets ambient sound in when you speak. The official app only enables it on Bluetooth")
            Chave { chave: "smart_talk"; composto: true; Accessible.name: ctl.t("Smart Talk") }
        }
        Linha {
            nome: ctl.t("Chat optimizer"); desc: ctl.t("Internal headset feature; the official app doesn't show it")
            Chave { chave: "chat_opt"; Accessible.name: ctl.t("Chat optimizer") }
        }
        Linha {
            nome: ctl.t("Voice prompts"); desc: ctl.t("Headset voice when powering on, connecting, etc.")
            Chave { chave: "voice_prompt"; Accessible.name: ctl.t("Voice prompts") }
        }
    }
    Titulo { text: ctl.t("System") }
    Grupo {
        Linha {
            nome: ctl.t("Auto power off"); desc: ctl.t("Turns the headset off after a while idle")
            Chave { chave: "auto_off"; composto: true; Accessible.name: ctl.t("Auto power off") }
            Opcoes { chave: "auto_off"; sub: "min"; opcoes: [[30, "30 min"], [60, "1 h"], [120, "2 h"]] }
        }
    }
}
